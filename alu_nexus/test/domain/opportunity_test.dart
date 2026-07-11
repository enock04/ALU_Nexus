import 'package:flutter_test/flutter_test.dart';

import 'package:alu_nexus/domain/opportunities/opportunity.dart';

void main() {
  group('OpportunityCategory', () {
    test('value/fromValue round-trip for every category', () {
      for (final category in OpportunityCategory.values) {
        expect(OpportunityCategory.fromValue(category.value), category);
      }
    });

    test('fromValue throws on an unrecognized string', () {
      expect(() => OpportunityCategory.fromValue('bogus'), throwsArgumentError);
    });
  });

  group('OpportunityType', () {
    test('value/fromValue round-trip for every type', () {
      for (final type in OpportunityType.values) {
        expect(OpportunityType.fromValue(type.value), type);
      }
    });

    test('fromValue throws on an unrecognized string', () {
      expect(() => OpportunityType.fromValue('bogus'), throwsArgumentError);
    });
  });

  group('OpportunityLocation', () {
    test('value/fromValue round-trip for every location', () {
      for (final location in OpportunityLocation.values) {
        expect(OpportunityLocation.fromValue(location.value), location);
      }
    });

    test('fromValue throws on an unrecognized string', () {
      expect(() => OpportunityLocation.fromValue('bogus'), throwsArgumentError);
    });
  });

  group('OpportunityStatus', () {
    test('value/fromValue round-trip for every status', () {
      for (final status in OpportunityStatus.values) {
        expect(OpportunityStatus.fromValue(status.value), status);
      }
    });

    test('fromValue throws on an unrecognized string', () {
      expect(() => OpportunityStatus.fromValue('bogus'), throwsArgumentError);
    });
  });
}
