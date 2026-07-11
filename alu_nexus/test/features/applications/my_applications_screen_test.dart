import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/core/theme/app_theme.dart';
import 'package:alu_nexus/domain/applications/application.dart';
import 'package:alu_nexus/features/applications/application/application_providers.dart';
import 'package:alu_nexus/features/applications/presentation/my_applications_screen.dart';
import 'package:alu_nexus/features/applications/presentation/widgets/application_status_chip.dart';

import '../../support/fakes.dart';

Application _application({required ApplicationStatus status}) {
  final at = DateTime(2026, 7, 9);
  return Application(
    id: 'opp1_student1',
    opportunityId: 'opp1',
    opportunityTitle: 'Backend Intern',
    studentId: 'student1',
    studentName: 'Ada Lovelace',
    studentEmail: 'ada@alu.dev',
    startupId: 'startup1',
    founderUid: 'founder1',
    status: status,
    statusHistory: [ApplicationStatusEvent(status: status, at: at)],
    appliedAt: at,
    updatedAt: at,
  );
}

void main() {
  testWidgets('shows an empty-state message when the student has no applications', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testAuthOverrides(),
          myApplicationsProvider.overrideWith((ref) => Stream.value(const [])),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const MyApplicationsScreen()),
      ),
    );
    await tester.pump();

    expect(find.text("You haven't applied to anything yet."), findsOneWidget);
  });

  testWidgets('lists each application with its title and current status', (tester) async {
    final applications = [
      _application(status: ApplicationStatus.applied),
      _application(status: ApplicationStatus.interview),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testAuthOverrides(),
          myApplicationsProvider.overrideWith((ref) => Stream.value(applications)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const MyApplicationsScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('Backend Intern'), findsNWidgets(2));
    expect(find.widgetWithText(ApplicationStatusChip, 'Applied'), findsOneWidget);
    expect(find.widgetWithText(ApplicationStatusChip, 'Interview'), findsOneWidget);
  });
}
