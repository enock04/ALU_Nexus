import 'app_notification.dart';

/// Reads/writes `notifications/{id}`. Notifications are written client-side
/// (e.g. by [ApplicationController] when a founder changes an application's
/// status) — see docs/Phase1_Architecture_and_Firestore_Schema.md §3.2
/// ("new alerts appear as they're written by Cloud Functions or
/// client-side triggers"); this project has no Cloud Functions.
abstract class NotificationRepository {
  String newId();

  Future<void> create(AppNotification notification);

  Future<void> markRead(String notificationId);

  /// The signed-in user's notifications, newest first.
  Stream<List<AppNotification>> watchForUser(String userId);
}
