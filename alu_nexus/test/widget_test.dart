import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/main.dart';

void main() {
  testWidgets('AluNexusApp builds without error', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: AluNexusApp()),
    );

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
