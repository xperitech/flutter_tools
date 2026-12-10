import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:update_service/update_service.dart';

// createDefault() with the real store client, but no network: requests are
// recorded. Widget tests run as Android, so these are Google Play requests.
void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Example',
      packageName: 'com.example.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  Future<List<String?>> requestedCountries(
    Future<void> Function() checks,
  ) async {
    final countries = <String?>[];
    await http.runWithClient(checks, () {
      return MockClient((request) async {
        countries.add(request.url.queryParameters['gl']);
        return http.Response('', 404);
      });
    });
    return countries;
  }

  testWidgets('asks the store of the device locale region at every check', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    final service = UpdateService.createDefault();

    final countries = await requestedCountries(() async {
      tester.platformDispatcher.localeTestValue = const Locale('nb', 'NO');
      await service.checkStatus();
      tester.platformDispatcher.localeTestValue = const Locale('sv', 'SE');
      await service.checkStatus();
    });

    expect(countries, ['NO', 'SE']);
  });

  testWidgets('a country passed to createDefault wins', (tester) async {
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    tester.platformDispatcher.localeTestValue = const Locale('nb', 'NO');
    final service = UpdateService.createDefault(country: 'dk');

    final countries = await requestedCountries(service.checkStatus);

    expect(countries, ['DK']);
  });
}
