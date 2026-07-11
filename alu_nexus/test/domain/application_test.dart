import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/domain/applications/application.dart';

void main() {
  group('ApplicationStatus', () {
    test('value/fromValue round-trip for every status', () {
      for (final status in ApplicationStatus.values) {
        expect(ApplicationStatus.fromValue(status.value), status);
      }
    });

    test('fromValue throws on an unrecognized string', () {
      expect(() => ApplicationStatus.fromValue('not_a_real_status'), throwsArgumentError);
    });

    test('every status has a distinct display label', () {
      final labels = ApplicationStatus.values.map((s) => s.label).toSet();
      expect(labels.length, ApplicationStatus.values.length);
    });
  });
}
