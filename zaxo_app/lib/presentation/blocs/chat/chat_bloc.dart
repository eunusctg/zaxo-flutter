import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:zaxo/domain/entities/chat.dart';

import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc() : super(const ChatInitial()) {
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

  Future<void> _onChatStarted(ChatStarted event, Emitter<ChatState> emit) async {
    emit(const ChatLoading());
    // For demo, emit empty loaded state - data comes from Firebase Realtime DB
    emit(const ChatLoaded(
      chats: [],
      filteredChats: [],
      selectedChatIds: {},
      searchQuery: '',
      isSelecting: false,
    ));
  }

  Future<void> _onChatRefreshed(ChatRefreshed event, Emitter<ChatState> emit) async {
    // Will be implemented with Firebase Realtime DB
  }

  Future<void> _onChatSelected(ChatSelected event, Emitter<ChatState> emit) async {}

  Future<void> _onChatCreated(ChatCreated event, Emitter<ChatState> emit) async {}

  Future<void> _onChatDeleted(ChatDeleted event, Emitter<ChatState> emit) async {}

  Future<void> _onChatArchived(ChatArchived event, Emitter<ChatState> emit) async {}

  Future<void> _onChatPinned(ChatPinned event, Emitter<ChatState> emit) async {}

  Future<void> _onChatMuted(ChatMuted event, Emitter<ChatState> emit) async {}

  void _onSearchQueryChanged(ChatSearchQueryChanged event, Emitter<ChatState> emit) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      final filtered = _filterChats(currentState.chats, event.query);
      emit(currentState.copyWith(searchQuery: event.query, filteredChats: filtered));
    }
  }

  void _onSelectionModeToggled(ChatSelectionModeToggled event, Emitter<ChatState> emit) {
    final currentState = state;
    if (currentState is ChatLoaded) {
      emit(currentState.copyWith(
        isSelecting: event.isSelecting,
        selectedChatIds: event.isSelecting ? currentState.selectedChatIds : const {},
      ));
    }
  }

  void _onSelectionToggled(ChatSelectionToggled event, Emitter<ChatState> emit) {
    final currentState = state;
    if (currentState is ChatLoaded && currentState.isSelecting) {
      final updated = Set<String>.from(currentState.selectedChatIds);
      if (updated.contains(event.chatId)) {
        updated.remove(event.chatId);
      } else {
        updated.add(event.chatId);
      }
      emit(currentState.copyWith(selectedChatIds: updated));
    }
  }

  List<Chat> _filterChats(List<Chat> chats, String query) {
    if (query.trim().isEmpty) return chats;
    final lowerQuery = query.toLowerCase();
    return chats.where((chat) {
      if (chat.isGroup && chat.groupName?.toLowerCase().contains(lowerQuery) == true) return true;
      if (chat.participantNames.any((name) => name.toLowerCase().contains(lowerQuery))) return true;
      if (chat.lastMessageText?.toLowerCase().contains(lowerQuery) == true) return true;
      return false;
    }).toList();
  }
}
