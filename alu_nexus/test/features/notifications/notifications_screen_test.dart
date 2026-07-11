import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/core/theme/app_theme.dart';
import 'package:alu_nexus/domain/notifications/app_notification.dart';
import 'package:alu_nexus/features/notifications/application/notification_providers.dart';
import 'package:alu_nexus/features/notifications/presentation/notifications_screen.dart';

import '../../support/fakes.dart';

AppNotification _notification({required bool read}) {
  return AppNotification(
    id: 'n1',
    userId: 'student1',
    type: NotificationType.applicationStatus,
    title: 'Application update: Backend Intern',
    body: 'Your application is now "Interview".',
    read: read,
    createdAt: DateTime(2026, 7, 9),
  );
}

void main() {
  testWidgets('shows an empty-state message with no notifications', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testAuthOverrides(),
          notificationsProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const NotificationsScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('No notifications yet.'), findsOneWidget);
  });

  testWidgets('shows the filled bell icon for an unread notification', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testAuthOverrides(),
          notificationsProvider.overrideWith((ref) => Stream.value([_notification(read: false)])),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const NotificationsScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Application update: Backend Intern'), findsOneWidget);
    expect(find.byIcon(Icons.notifications), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none), findsNothing);
  });

  testWidgets('shows the outline bell icon for a read notification', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testAuthOverrides(),
          notificationsProvider.overrideWith((ref) => Stream.value([_notification(read: true)])),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const NotificationsScreen()),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.notifications_none), findsOneWidget);
  });
}
