import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/domain/notifications/app_notification.dart';

void main() {
  test('NotificationType value/fromValue round-trip for every type', () {
    for (final type in NotificationType.values) {
      expect(NotificationType.fromValue(type.value), type);
    }
  });

  test('fromValue throws on an unrecognized string', () {
    expect(() => NotificationType.fromValue('bogus'), throwsArgumentError);
  });
}
