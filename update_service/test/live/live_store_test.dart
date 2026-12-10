// Hits the real App Store and Google Play. Skipped by default (dart_test.yaml).
// Run with: flutter test --run-skipped -t live
@Tags(['live'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:update_service/src/internal/app_version.dart';
import 'package:update_service/src/internal/store_version_service.dart';

void main() {
  final minimum = AppVersion.parse('100');

  test('reads the Firefox version from Google Play', () async {
    final service = HttpVersionService()..isInDebugMode = true;
    final version = await service.fetchPlayStoreVersion('org.mozilla.firefox');

    expect(version, isNotNull);
    expect(AppVersion.parse(version!) > minimum, isTrue, reason: version);
  });

  test('reads the Firefox version and app id from the App Store', () async {
    final service = HttpVersionService();
    final version = await service.fetchAppStoreVersion(
      'org.mozilla.ios.Firefox',
    );

    expect(version, isNotNull);
    expect(AppVersion.parse(version!) > minimum, isTrue, reason: version);
    expect(
      await service.fetchAppStoreAppId('org.mozilla.ios.Firefox'),
      989804926,
    );
  });

  test('uses the default App Store for a country Apple rejects', () async {
    final version = await HttpVersionService().fetchAppStoreVersion(
      'org.mozilla.ios.Firefox',
      country: 'ZZ',
    );

    expect(version, isNotNull);
  });

  test('reads the Firefox version from the Norwegian stores', () async {
    final service = HttpVersionService()..isInDebugMode = true;

    for (final version in [
      await service.fetchPlayStoreVersion('org.mozilla.firefox', country: 'NO'),
      await service.fetchAppStoreVersion(
        'org.mozilla.ios.Firefox',
        country: 'NO',
      ),
    ]) {
      expect(version, isNotNull);
      expect(AppVersion.parse(version!) > minimum, isTrue, reason: version);
    }
  });
}
