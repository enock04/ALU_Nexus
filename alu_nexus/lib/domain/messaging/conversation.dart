/// Mirrors `conversations/{id}` in docs/Phase1_Architecture_and_Firestore_Schema.md.
///
/// The doc id is always the same as [applicationId] — one conversation per
/// application, deterministically — so "does a conversation already exist
/// for this application?" is a single-doc read rather than a query, exactly
/// like [Application.id] does for one-application-per-posting (see
/// ApplicationRepository's doc comment).
///
/// [studentName]/[startupName]/[opportunityTitle] are denormalized from the
/// [Application] at conversation-creation time, for the same reason
/// [Application] denormalizes them from `users`/`startups`/`opportunities`:
/// `users/{uid}` documents are self-read-only, so neither participant could
/// otherwise read the other's display name.
class Conversation {
  const Conversation({
    required this.id,
    required this.applicationId,
    required this.studentId,
    required this.founderUid,
    required this.studentName,
    required this.startupName,
    required this.opportunityTitle,
    required this.createdAt,
    required this.lastMessageAt,
    this.lastMessage,
  });

  final String id;
  final String applicationId;
  final String studentId;
  final String founderUid;
  final String studentName;
  final String startupName;
  final String opportunityTitle;
  final String? lastMessage;
  final DateTime createdAt;
  final DateTime lastMessageAt;

  /// Stored as a real array field (not derived) so Firestore can
  /// `array-contains` query it directly — see [MessagingRepository.watchConversationsForUser].
  List<String> get participantIds => [studentId, founderUid];
}

/// Mirrors a doc in the `conversations/{id}/messages` subcollection.
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
    required this.readBy,
  });

  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final List<String> readBy;
}
