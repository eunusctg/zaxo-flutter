import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:zaxo/domain/entities/message.dart';
import 'package:zaxo/domain/repositories/message_repository.dart';

import 'message_event.dart';
import 'message_state.dart';

class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final MessageRepository _messageRepository;
  final Uuid _uuid;

  StreamSubscription<List<Message>>? _messagesSubscription;
  String? _currentChatId;

  MessageBloc({
    required MessageRepository messageRepository,
    Uuid? uuid,
  })  : _messageRepository = messageRepository,
        _uuid = uuid ?? const Uuid(),
        super(const MessageInitial()) {
    on<MessageLoadRequested>(_onMessageLoadRequested);
    on<MessageSent>(_onMessageSent);
    on<MessageDeleted>(_onMessageDeleted);
    on<MessageStarred>(_onMessageStarred);
    on<MessageStatusUpdated>(_onMessageStatusUpdated);
  }

  // ─── MessageLoadRequested ─────────────────────────────────────

  Future<void> _onMessageLoadRequested(
    MessageLoadRequested event,
    Emitter<MessageState> emit,
  ) async {
    // If we're loading a different chat, cancel the old subscription.
    if (_currentChatId != event.chatId) {
      _messagesSubscription?.cancel();
      _currentChatId = event.chatId;
    }

    emit(const MessageLoading());

    try {
      // Fetch messages once for immediate display.
      final messages = await _messageRepository.getMessages(
        chatId: event.chatId,
      );

      emit(MessageLoaded(
        messages: messages,
        chatId: event.chatId,
      ));

      // Subscribe to real-time updates for this chat.
      _messagesSubscription?.cancel();
      _messagesSubscription =
          _messageRepository.watchMessages(chatId: event.chatId).listen(
        (List<Message> updatedMessages) {
          if (!isClosed && _currentChatId == event.chatId) {
            final currentState = state;
            if (currentState is MessageLoaded ||
                currentState is MessageSending) {
              final existingMessages = currentState is MessageLoaded
                  ? currentState.messages
                  : (currentState as MessageSending).messages;

              // Merge: keep any optimistic "sending" messages, update
              // with real data from the stream.
              final merged = _mergeMessages(existingMessages, updatedMessages);

              emit(MessageLoaded(
                messages: merged,
                chatId: event.chatId,
              ));
            }
          }
        },
        onError: (Object e) {
          if (!isClosed) {
            emit(MessageError(e.toString()));
          }
        },
      );
    } catch (e) {
      emit(MessageError(e.toString()));
    }
  }

  // ─── MessageSent ──────────────────────────────────────────────

  Future<void> _onMessageSent(
    MessageSent event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    final List<Message> currentMessages;

    if (currentState is MessageLoaded) {
      currentMessages = currentState.messages;
    } else if (currentState is MessageSending) {
      currentMessages = currentState.messages;
    } else {
      currentMessages = [];
    }

    // Create an optimistic message for instant UI feedback.
    final optimisticMessage = Message(
      id: _uuid.v4(),
      chatId: event.chatId,
      senderId: '', // Will be filled by the repository from the auth state.
      content: event.content,
      type: event.type,
      replyToId: event.replyToId,
      status: MessageStatus.sending,
      isStarred: false,
      createdAt: DateTime.now(),
    );

    // Emit sending state with the optimistic message appended.
    final sendingMessages = [...currentMessages, optimisticMessage];
    emit(MessageSending(
      messages: sendingMessages,
      chatId: event.chatId,
    ));

    try {
      // Persist the message via the repository.
      final sentMessage = await _messageRepository.sendMessage(
        chatId: event.chatId,
        content: event.content,
        type: event.type,
        replyToId: event.replyToId,
      );

      // Replace the optimistic message with the confirmed one.
      final confirmedMessages = sendingMessages.map((m) {
        if (m.id == optimisticMessage.id) {
          return sentMessage;
        }
        return m;
      }).toList();

      emit(MessageLoaded(
        messages: confirmedMessages,
        chatId: event.chatId,
      ));
    } catch (e) {
      // Mark the optimistic message as failed.
      final failedMessages = sendingMessages.map((m) {
        if (m.id == optimisticMessage.id) {
          return m.copyWith(status: MessageStatus.failed);
        }
        return m;
      }).toList();

      emit(MessageLoaded(
        messages: failedMessages,
        chatId: event.chatId,
      ));
    }
  }

  // ─── MessageDeleted ───────────────────────────────────────────

  Future<void> _onMessageDeleted(
    MessageDeleted event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded && currentState is! MessageSending) {
      return;
    }

    final messages = currentState is MessageLoaded
        ? currentState.messages
        : (currentState as MessageSending).messages;
    final chatId = currentState is MessageLoaded
        ? currentState.chatId
        : (currentState as MessageSending).chatId;

    // Optimistically remove the message.
    final updatedMessages =
        messages.where((m) => m.id != event.messageId).toList();

    emit(MessageLoaded(
      messages: updatedMessages,
      chatId: chatId,
    ));

    try {
      await _messageRepository.deleteMessage(event.messageId);
    } catch (e) {
      // Revert the optimistic deletion on failure.
      emit(MessageLoaded(
        messages: messages,
        chatId: chatId,
      ));
      emit(MessageError(e.toString()));
    }
  }

  // ─── MessageStarred ───────────────────────────────────────────

  Future<void> _onMessageStarred(
    MessageStarred event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded && currentState is! MessageSending) {
      return;
    }

    final messages = currentState is MessageLoaded
        ? currentState.messages
        : (currentState as MessageSending).messages;
    final chatId = currentState is MessageLoaded
        ? currentState.chatId
        : (currentState as MessageSending).chatId;

    // Optimistically toggle the starred state.
    final updatedMessages = messages.map((m) {
      if (m.id == event.messageId) {
        return m.copyWith(isStarred: !m.isStarred);
      }
      return m;
    }).toList();

    emit(MessageLoaded(
      messages: updatedMessages,
      chatId: chatId,
    ));

    try {
      final message = messages.firstWhere((m) => m.id == event.messageId);
      await _messageRepository.toggleStarMessage(
        messageId: event.messageId,
        isStarred: !message.isStarred,
      );
    } catch (e) {
      // Revert on failure.
      emit(MessageLoaded(
        messages: messages,
        chatId: chatId,
      ));
      emit(MessageError(e.toString()));
    }
  }

  // ─── MessageStatusUpdated ─────────────────────────────────────

  Future<void> _onMessageStatusUpdated(
    MessageStatusUpdated event,
    Emitter<MessageState> emit,
  ) async {
    final currentState = state;
    if (currentState is! MessageLoaded && currentState is! MessageSending) {
      return;
    }

    final messages = currentState is MessageLoaded
        ? currentState.messages
        : (currentState as MessageSending).messages;
    final chatId = currentState is MessageLoaded
        ? currentState.chatId
        : (currentState as MessageSending).chatId;

    final updatedMessages = messages.map((m) {
      if (m.id == event.messageId) {
        return m.copyWith(status: event.status);
      }
      return m;
    }).toList();

    emit(MessageLoaded(
      messages: updatedMessages,
      chatId: chatId,
    ));

    try {
      await _messageRepository.updateMessageStatus(
        messageId: event.messageId,
        status: event.status,
      );
    } catch (e) {
      // Silently fail — status updates are non-critical.
    }
  }

  // ─── Helpers ──────────────────────────────────────────────────

  /// Merge existing local messages with server messages, keeping
  /// any optimistic "sending" messages that haven't been confirmed yet.
  List<Message> _mergeMessages(
    List<Message> localMessages,
    List<Message> serverMessages,
  ) {
    final serverIds = serverMessages.map((m) => m.id).toSet();

    // Keep optimistic messages that are still in "sending" state and
    // haven't appeared on the server yet.
    final optimisticMessages = localMessages
        .where((m) =>
            m.status == MessageStatus.sending && !serverIds.contains(m.id))
        .toList();

    return [...serverMessages, ...optimisticMessages]
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  @override
  Future<void> close() {
    _messagesSubscription?.cancel();
    return super.close();
  }
}
