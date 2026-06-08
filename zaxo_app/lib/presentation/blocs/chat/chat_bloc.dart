import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:zaxo/domain/entities/chat.dart';
import 'package:zaxo/domain/repositories/chat_repository.dart';

import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository _chatRepository;
  StreamSubscription<List<Chat>>? _chatsSubscription;

  ChatBloc({
    required ChatRepository chatRepository,
  })  : _chatRepository = chatRepository,
        super(const ChatInitial()) {
    on<ChatStarted>(_onChatStarted);
    on<ChatRefreshed>(_onChatRefreshed);
    on<ChatSelected>(_onChatSelected);
    on<ChatCreated>(_onChatCreated);
    on<ChatDeleted>(_onChatDeleted);
    on<ChatArchived>(_onChatArchived);
    on<ChatPinned>(_onChatPinned);
    on<ChatMuted>(_onChatMuted);
    on<ChatSearchQueryChanged>(_onSearchQueryChanged);
    on<ChatSelectionModeToggled>(_onSelectionModeToggled);
    on<ChatSelectionToggled>(_onSelectionToggled);
  }

  // ─── ChatStarted ──────────────────────────────────────────────

  Future<void> _onChatStarted(
    ChatStarted event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatLoading());

    // Subscribe to real-time chat updates.
    _chatsSubscription?.cancel();
    _chatsSubscription = _chatRepository.watchChats().listen(
      (List<Chat> chats) {
        if (!isClosed) {
          final currentState = state;
          if (currentState is ChatLoaded) {
            final filtered = _filterChats(chats, currentState.searchQuery);
            emit(currentState.copyWith(
              chats: chats,
              filteredChats: filtered,
            ));
          } else {
            emit(ChatLoaded(
              chats: chats,
              filteredChats: chats,
              selectedChatIds: const {},
              searchQuery: '',
              isSelecting: false,
            ));
          }
        }
      },
      onError: (Object e) {
        if (!isClosed) {
          emit(ChatError(e.toString()));
        }
      },
    );
  }

  // ─── ChatRefreshed ────────────────────────────────────────────

  Future<void> _onChatRefreshed(
    ChatRefreshed event,
    Emitter<ChatState> emit,
  ) async {
    try {
      final chats = await _chatRepository.getChats();
      final currentState = state;
      final query = currentState is ChatLoaded ? currentState.searchQuery : '';
      final filtered = _filterChats(chats, query);

      emit(ChatLoaded(
        chats: chats,
        filteredChats: filtered,
        selectedChatIds: currentState is ChatLoaded
            ? currentState.selectedChatIds
            : const {},
        searchQuery: query,
        isSelecting:
            currentState is ChatLoaded ? currentState.isSelecting : false,
      ));
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // ─── ChatSelected ─────────────────────────────────────────────

  Future<void> _onChatSelected(
    ChatSelected event,
    Emitter<ChatState> emit,
  ) async {
    // Mark chat as read when selected.
    try {
      await _chatRepository.markAsRead(event.chatId);
    } catch (_) {
      // Silently fail — non-critical operation.
    }
  }

  // ─── ChatCreated ──────────────────────────────────────────────

  Future<void> _onChatCreated(
    ChatCreated event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _chatRepository.createChat(
        participantIds: event.participantIds,
        isGroup: event.isGroup,
        groupName: event.groupName,
      );
      // The real-time subscription will pick up the new chat automatically.
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // ─── ChatDeleted ──────────────────────────────────────────────

  Future<void> _onChatDeleted(
    ChatDeleted event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _chatRepository.deleteChat(event.chatId);

      // Remove from local selection if present.
      final currentState = state;
      if (currentState is ChatLoaded) {
        final updatedSelected = Set<String>.from(currentState.selectedChatIds)
          ..remove(event.chatId);
        if (updatedSelected.length != currentState.selectedChatIds.length) {
          emit(currentState.copyWith(selectedChatIds: updatedSelected));
        }
      }
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // ─── ChatArchived ─────────────────────────────────────────────

  Future<void> _onChatArchived(
    ChatArchived event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _chatRepository.archiveChat(
        chatId: event.chatId,
        isArchived: event.isArchived,
      );
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // ─── ChatPinned ───────────────────────────────────────────────

  Future<void> _onChatPinned(
    ChatPinned event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _chatRepository.pinChat(
        chatId: event.chatId,
        isPinned: event.isPinned,
      );
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // ─── ChatMuted ────────────────────────────────────────────────

  Future<void> _onChatMuted(
    ChatMuted event,
    Emitter<ChatState> emit,
  ) async {
    try {
      await _chatRepository.muteChat(
        chatId: event.chatId,
        isMuted: event.isMuted,
      );
    } catch (e) {
      emit(ChatError(e.toString()));
    }
  }

  // ─── SearchQueryChanged ───────────────────────────────────────

  void _onSearchQueryChanged(
    ChatSearchQueryChanged event,
    Emitter<ChatState> emit,
  ) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      final filtered = _filterChats(currentState.chats, event.query);
      emit(currentState.copyWith(
        searchQuery: event.query,
        filteredChats: filtered,
      ));
    }
  }

  // ─── SelectionModeToggled ─────────────────────────────────────

  void _onSelectionModeToggled(
    ChatSelectionModeToggled event,
    Emitter<ChatState> emit,
  ) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      emit(currentState.copyWith(
        isSelecting: event.isSelecting,
        // Clear selections when exiting selection mode.
        selectedChatIds:
            event.isSelecting ? currentState.selectedChatIds : const {},
      ));
    }
  }

  // ─── SelectionToggled ─────────────────────────────────────────

  void _onSelectionToggled(
    ChatSelectionToggled event,
    Emitter<ChatState> emit,
  ) {
    final currentState = state;
    if (currentState is ChatLoaded && currentState.isSelecting) {
      final updated = Set<String>.from(currentState.selectedChatIds);
      if (updated.contains(event.chatId)) {
        updated.remove(event.chatId);
      } else {
        updated.add(event.chatId);
      }

      emit(currentState.copyWith(
        selectedChatIds: updated,
      ));
    }
  }

  // ─── Helper: Filter chats by search query ─────────────────────

  List<Chat> _filterChats(List<Chat> chats, String query) {
    if (query.trim().isEmpty) return chats;

    final lowerQuery = query.toLowerCase();
    return chats.where((chat) {
      // Search in group name.
      if (chat.isGroup &&
          chat.groupName?.toLowerCase().contains(lowerQuery) == true) {
        return true;
      }

      // Search in participant names.
      if (chat.participantNames
          .any((name) => name.toLowerCase().contains(lowerQuery))) {
        return true;
      }

      // Search in last message preview.
      if (chat.lastMessageText?.toLowerCase().contains(lowerQuery) == true) {
        return true;
      }

      return false;
    }).toList();
  }

  @override
  Future<void> close() {
    _chatsSubscription?.cancel();
    return super.close();
  }
}
