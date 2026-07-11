import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../domain/notifications/app_notification.dart';
import '../application/notification_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  void _handleTap(BuildContext context, WidgetRef ref, AppNotification notification) {
    if (!notification.read) {
      ref.read(notificationControllerProvider.notifier).markRead(notification.id);
    }
    if (notification.type == NotificationType.newMessage && notification.relatedId != null) {
      context.pushNamed('conversation', pathParameters: {'id': notification.relatedId!});
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: notificationsAsync.when(
        loading: () => const LoadingView(),
        error: (error, _) => ErrorView(message: error.toString()),
        data: (notifications) {
          if (notifications.isEmpty) {
            return Center(
              child: Text('No notifications yet.', style: Theme.of(context).textTheme.bodyMedium),
            );
          }

          return ListView.separated(
            itemCount: notifications.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return ListTile(
                tileColor: notification.read ? null : context.colors.surfaceMuted,
                leading: Icon(
                  notification.read ? Icons.notifications_none : Icons.notifications,
                  color: notification.read ? context.colors.textMuted : AppColors.gradientStart,
                ),
                title: Text(
                  notification.title,
                  style: TextStyle(fontWeight: notification.read ? FontWeight.normal : FontWeight.w600),
                ),
                subtitle: Text('${notification.body}\n${DateFormat.yMMMd().add_jm().format(notification.createdAt)}'),
                isThreeLine: true,
                onTap: (notification.read && notification.type != NotificationType.newMessage)
                    ? null
                    : () => _handleTap(context, ref, notification),
              );
            },
          );
        },
      ),
    );
  }
}
