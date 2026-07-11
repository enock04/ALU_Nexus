import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/domain/startups/startup.dart';

void main() {
  test('VerificationStatus value/fromValue round-trip for every status', () {
    for (final status in VerificationStatus.values) {
      expect(VerificationStatus.fromValue(status.value), status);
    }
  });

  test('fromValue throws on an unrecognized string', () {
    expect(() => VerificationStatus.fromValue('bogus'), throwsArgumentError);
  });
}
