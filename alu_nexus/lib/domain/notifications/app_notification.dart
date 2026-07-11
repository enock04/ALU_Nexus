enum NotificationType {
  applicationStatus,
  newMessage,
  verificationResult,
  newOpportunityMatch;

  String get value => switch (this) {
        NotificationType.applicationStatus => 'application_status',
        NotificationType.newMessage => 'new_message',
        NotificationType.verificationResult => 'verification_result',
        NotificationType.newOpportunityMatch => 'new_opportunity_match',
      };

  static NotificationType fromValue(String value) => switch (value) {
        'application_status' => NotificationType.applicationStatus,
        'new_message' => NotificationType.newMessage,
        'verification_result' => NotificationType.verificationResult,
        'new_opportunity_match' => NotificationType.newOpportunityMatch,
        _ => throw ArgumentError('Unknown notification type: $value'),
      };
}

/// Mirrors `notifications/{id}` in docs/Phase1_Architecture_and_Firestore_Schema.md.
///
/// Only [NotificationType.applicationStatus] is fired anywhere yet (Phase
/// 7's stated scope). The other three types stay defined here because
/// they're part of the documented schema, ready for Phase 8 (messaging) and
/// a possible Phase 4 retrofit (verification result) to start writing them.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
    this.relatedId,
  });

  final String id;
  final String userId;
  final NotificationType type;
  final String title;
  final String body;
  final String? relatedId;
  final bool read;
  final DateTime createdAt;
}
