import 'package:bloc/bloc.dart';
import 'package:zaxo/domain/entities/message.dart';

import 'message_event.dart';
import 'message_state.dart';

class MessageBloc extends Bloc<MessageEvent, MessageState> {
  MessageBloc() : super(const MessageInitial()) {
    on<MessageLoadRequested>(_onLoadRequested);
    on<MessageSent>(_onSent);
    on<MessageDeleted>(_onDeleted);
    on<MessageStarred>(_onStarred);
    on<MessageStatusUpdated>(_onStatusUpdated);
  }

  Future<void> _onLoadRequested(MessageLoadRequested event, Emitter<MessageState> emit) async {
    emit(const MessageLoading());
    emit(MessageLoaded(messages: [], chatId: event.chatId));
  }

  Future<void> _onSent(MessageSent event, Emitter<MessageState> emit) async {}

  Future<void> _onDeleted(MessageDeleted event, Emitter<MessageState> emit) async {}

  Future<void> _onStarred(MessageStarred event, Emitter<MessageState> emit) async {}

  Future<void> _onStatusUpdated(MessageStatusUpdated event, Emitter<MessageState> emit) async {}
}
