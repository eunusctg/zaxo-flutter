import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:zaxo/domain/entities/user.dart' show User as DomainUser;
import '../../models/chat_model.dart';
import '../../models/message_model.dart';
import '../../models/user_model.dart';

/// Abstract interface for Firebase data operations.
/// Implementations handle direct Firebase Auth / Firestore interactions.
abstract class FirebaseDataSource {
  /// Get the current Firebase user.
  User? get currentUser;

  // ─── User Operations ──────────────────────────────────────────────────────

  /// Create a user document in Firestore.
  Future<void> createUserDocument(DomainUser user);

  /// Update the online status of a user.
  Future<void> updateUserOnlineStatus(String userId, {required bool isOnline});

  /// Get a user document by ID.
  Future<DomainUser?> getUserDocument(String userId);

  /// Fetch participant details for a list of user IDs.
  Future<List<UserModel>> fetchParticipants(List<String> userIds);

  // ─── Chat Operations ──────────────────────────────────────────────────────

  /// Get a real-time stream of chats for a user.
  Stream<List<ChatModel>> chatsStream(String userId);

  /// Create a chat document in Firestore.
  Future<void> createChat({
    required List<String> participantIds,
    required bool isGroup,
    String? groupName,
  });

  /// Delete a chat document from Firestore.
  Future<void> deleteChat(String chatId);

  /// Archive a chat.
  Future<void> archiveChat(String chatId);

  /// Pin a chat.
  Future<void> pinChat(String chatId);

  // ─── Message Operations ───────────────────────────────────────────────────

  /// Get a real-time stream of messages for a chat.
  Stream<List<MessageModel>> messagesStream(String chatId);

  /// Send a message to a chat in Firestore.
  Future<MessageModel> sendMessage(String chatId, Map<String, dynamic> messageData);

  /// Delete a message from Firestore.
  Future<void> deleteMessage(String chatId, String messageId);

  /// Toggle the starred state of a message.
  Future<void> toggleStarMessage(String chatId, String messageId, bool isStarred);

  /// Update the status of a message.
  Future<void> updateMessageStatus(String chatId, String messageId, String status);
}
