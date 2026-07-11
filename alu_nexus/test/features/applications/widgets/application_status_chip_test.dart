import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/core/theme/app_theme.dart';
import 'package:alu_nexus/domain/applications/application.dart';
import 'package:alu_nexus/features/applications/presentation/widgets/application_status_chip.dart';

void main() {
  testWidgets('renders the correct label for every application status', (tester) async {
    for (final status in ApplicationStatus.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(body: ApplicationStatusChip(status: status)),
        ),
      );

      expect(find.text(status.label), findsOneWidget, reason: 'missing label for $status');
    }
  });
}
