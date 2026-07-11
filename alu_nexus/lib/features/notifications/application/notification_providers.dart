import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/notifications/firestore_notification_repository.dart';
import '../../../domain/notifications/app_notification.dart';
import '../../../domain/notifications/notification_repository.dart';
import '../../auth/application/auth_providers.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) => FirestoreNotificationRepository());

/// The signed-in user's notifications, newest first.
final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final uid = ref.watch(authStateChangesProvider).valueOrNull;
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchForUser(uid);
});

/// Unread count, derived from [notificationsProvider] — no separate query.
final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider).valueOrNull ?? const [];
  return notifications.where((n) => !n.read).length;
});

final notificationControllerProvider =
    AsyncNotifierProvider<NotificationController, void>(NotificationController.new);

class NotificationController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> markRead(String notificationId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(notificationRepositoryProvider).markRead(notificationId));
  }
}
