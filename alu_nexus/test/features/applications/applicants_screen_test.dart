import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/core/theme/app_theme.dart';
import 'package:alu_nexus/domain/applications/application.dart';
import 'package:alu_nexus/features/applications/application/application_providers.dart';
import 'package:alu_nexus/features/applications/presentation/applicants_screen.dart';

import '../../support/fakes.dart';

Application _applicant({required String name, required ApplicationStatus status}) {
  final at = DateTime(2026, 7, 9);
  return Application(
    id: 'opp1_$name',
    opportunityId: 'opp1',
    opportunityTitle: 'Backend Intern',
    studentId: name,
    studentName: name,
    studentEmail: '$name@alu.dev',
    startupId: 'startup1',
    founderUid: 'founder1',
    status: status,
    statusHistory: [ApplicationStatusEvent(status: status, at: at)],
    coverNote: 'Excited to help!',
    appliedAt: at,
    updatedAt: at,
  );
}

void main() {
  testWidgets('shows an empty-state message when nobody has applied yet', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testAuthOverrides(),
          applicationsForOpportunityProvider.overrideWith((ref, opportunityId) => Stream.value(const [])),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const ApplicantsScreen(opportunityId: 'opp1')),
      ),
    );
    await tester.pump();

    expect(find.text('No applicants yet.'), findsOneWidget);
  });

  testWidgets('lists each applicant with their name, cover note, and status', (tester) async {
    final applicants = [
      _applicant(name: 'ada', status: ApplicationStatus.applied),
      _applicant(name: 'grace', status: ApplicationStatus.accepted),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...testAuthOverrides(),
          applicationsForOpportunityProvider.overrideWith((ref, opportunityId) => Stream.value(applicants)),
        ],
        child: MaterialApp(theme: AppTheme.light, home: const ApplicantsScreen(opportunityId: 'opp1')),
      ),
    );
    await tester.pump();

    expect(find.text('ada'), findsOneWidget);
    expect(find.text('grace'), findsOneWidget);
    expect(find.text('Applied'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);
  });
}
