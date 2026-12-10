import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:update_service/src/internal/store_country.dart';

void main() {
  group('resolveStoreCountry', () {
    test('uses the device region, in upper case', () {
      expect(resolveStoreCountry(deviceLocale: const Locale('nb', 'NO')), 'NO');
      expect(resolveStoreCountry(deviceLocale: const Locale('sv', 'se')), 'SE');
    });

    test('is null when the device has no region', () {
      expect(resolveStoreCountry(deviceLocale: const Locale('en')), isNull);
    });

    test('ignores a region that is not a two-letter country code', () {
      // Latin America: a region, but not a store country.
      expect(
        resolveStoreCountry(deviceLocale: const Locale('es', '419')),
        isNull,
      );
    });

    test('prefers a valid explicit country over the device region', () {
      expect(
        resolveStoreCountry(
          country: 'dk',
          deviceLocale: const Locale('nb', 'NO'),
        ),
        'DK',
      );
    });

    test('reads UK as GB, the code the stores use', () {
      expect(
        resolveStoreCountry(country: 'uk', deviceLocale: const Locale('en')),
        'GB',
      );
    });

    test('falls back to the device region for an invalid country', () {
      for (final invalid in ['Norway', 'N', '', '47', 'NOR']) {
        expect(
          resolveStoreCountry(
            country: invalid,
            deviceLocale: const Locale('nb', 'NO'),
          ),
          'NO',
          reason: invalid,
        );
      }
    });
  });
}
