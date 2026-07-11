import 'conversation.dart';

/// Reads/writes `conversations/{id}` and its `messages` subcollection.
///
/// [sendMessage] does a Firestore transaction: it creates the message doc
/// *and* updates the parent conversation's denormalized `lastMessage`/
/// `lastMessageAt` in one atomic write — same pattern as
/// `ApplicationRepository.submit`'s `applicantCount` increment, and for the
/// same reason (the inbox list reads `lastMessage`/`lastMessageAt` off the
/// conversation doc rather than querying the subcollection per row).
abstract class MessagingRepository {
  /// One conversation per application, deterministically — see
  /// [Conversation]'s doc comment.
  String conversationIdFor(String applicationId) => applicationId;

  /// Returns the existing conversation for [applicationId], or creates one
  /// if this is the first time either side has opened it.
  Future<Conversation> getOrCreateConversation({
    required String applicationId,
    required String studentId,
    required String founderUid,
    required String studentName,
    required String startupName,
    required String opportunityTitle,
  });

  Future<void> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  });

  /// Marks every message not sent by [uid] as read by [uid].
  Future<void> markRead({required String conversationId, required String uid});

  Stream<Conversation?> watchConversation(String id);

  /// All of the signed-in user's conversations, most recently active first.
  Stream<List<Conversation>> watchConversationsForUser(String uid);

  Stream<List<ChatMessage>> watchMessages(String conversationId);
}
