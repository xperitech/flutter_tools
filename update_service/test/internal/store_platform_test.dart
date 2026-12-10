import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:update_service/src/internal/store_platform.dart';

void main() {
  group('detectStorePlatform', () {
    test('web is unsupported even on a mobile OS', () {
      expect(
        detectStorePlatform(
          isWeb: true,
          targetPlatform: TargetPlatform.android,
        ),
        StorePlatform.unsupported,
      );
      expect(
        detectStorePlatform(isWeb: true, targetPlatform: TargetPlatform.iOS),
        StorePlatform.unsupported,
      );
    });

    test('maps Android and iOS to their stores', () {
      expect(
        detectStorePlatform(
          isWeb: false,
          targetPlatform: TargetPlatform.android,
        ),
        StorePlatform.android,
      );
      expect(
        detectStorePlatform(isWeb: false, targetPlatform: TargetPlatform.iOS),
        StorePlatform.ios,
      );
    });

    test('desktop platforms are unsupported', () {
      for (final platform in [
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
        TargetPlatform.fuchsia,
      ]) {
        expect(
          detectStorePlatform(isWeb: false, targetPlatform: platform),
          StorePlatform.unsupported,
          reason: platform.name,
        );
      }
    });
  });
}
