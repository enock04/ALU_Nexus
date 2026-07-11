import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/features/auth/presentation/sign_in_screen.dart';
import 'package:alu_nexus/main.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('a signed-out user lands on the sign-in screen', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: testAuthOverrides(),
        child: const AluNexusApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });
}
