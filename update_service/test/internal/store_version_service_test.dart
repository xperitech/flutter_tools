import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:update_service/src/internal/store_version_service.dart';

// Saved store answers for Firefox; refresh them with fixtures/sync_fixtures.sh.
final appStoreFirefoxOutput = File(
  'test/fixtures/appstore_firefox.json',
).readAsStringSync();
const appStoreEmptyOutput = '{"resultCount":0,"results":[]}';
final playStoreFirefoxOutput = File(
  'test/fixtures/playstore_firefox.html',
).readAsStringSync();

void main() async {
  group('HttpVersionService', () {
    group('asks the store of the given country', () {
      Future<List<Uri>> requests(
        Future<void> Function(HttpVersionService service) fetch,
      ) async {
        final urls = <Uri>[];
        await fetch(
          HttpVersionService(
            dataProvider: (url) async {
              urls.add(url);
              return url.host == 'itunes.apple.com'
                  ? appStoreFirefoxOutput
                  : playStoreFirefoxOutput;
            },
          ),
        );
        return urls;
      }

      test('App Store', () async {
        final urls = await requests(
          (s) => s.fetchAppStoreVersion('com.example.app', country: 'NO'),
        );
        expect(urls.single.queryParameters, {
          'bundleId': 'com.example.app',
          'country': 'no',
        });
      });

      test('App Store app id', () async {
        final urls = await requests(
          (s) => s.fetchAppStoreAppId('com.example.app', country: 'SE'),
        );
        expect(urls.single.queryParameters['country'], 'se');
      });

      test('Google Play', () async {
        final urls = await requests(
          (s) => s.fetchPlayStoreVersion('com.example.app', country: 'NO'),
        );
        expect(urls.single.queryParameters, {
          'id': 'com.example.app',
          'gl': 'NO',
        });
      });

      // Stores answer 400 for a country they have no store for (Apple: "uk",
      // "ir"). The default store's answer beats always giving `unknown`.
      test('asks the default store when a store rejects the country', () async {
        final requested = <Uri>[];
        final client = MockClient((request) async {
          requested.add(request.url);
          final query = request.url.queryParameters;
          if (query.containsKey('country') || query.containsKey('gl')) {
            return http.Response('', 400);
          }
          return http.Response.bytes(
            utf8.encode(
              request.url.host == 'itunes.apple.com'
                  ? appStoreFirefoxOutput
                  : playStoreFirefoxOutput,
            ),
            200,
            headers: {'content-type': 'text/html; charset=utf-8'},
          );
        });

        await http.runWithClient(() async {
          final service = HttpVersionService();
          expect(
            await service.fetchAppStoreVersion(
              'com.example.app',
              country: 'ZZ',
            ),
            '162.0',
          );
          expect(
            await service.fetchPlayStoreVersion(
              'com.example.app',
              country: 'ZZ',
            ),
            '161.0.1',
          );
          // Remembered: the next check asks the default store straight away.
          expect(
            await service.fetchAppStoreVersion(
              'com.example.app',
              country: 'ZZ',
            ),
            '162.0',
          );
        }, () => client);

        expect(requested.map((u) => u.queryParameters), [
          {'bundleId': 'com.example.app', 'country': 'zz'},
          {'bundleId': 'com.example.app'},
          {'id': 'com.example.app', 'gl': 'ZZ'},
          {'id': 'com.example.app'},
          {'bundleId': 'com.example.app'},
        ]);
      });

      // The app id is the same in every country, so openStore() can still
      // open the page of an app the country's store doesn't list.
      test('looks up the app id in the default store if the country store '
          'does not have the app', () async {
        final urls = <Uri>[];
        final service = HttpVersionService(
          dataProvider: (url) async {
            urls.add(url);
            return url.queryParameters.containsKey('country')
                ? appStoreEmptyOutput
                : appStoreFirefoxOutput;
          },
        );

        expect(
          await service.fetchAppStoreAppId('com.example.app', country: 'NO'),
          989804926,
        );
        expect(urls.map((u) => u.queryParameters['country']), ['no', null]);
      });

      test('nothing without a country, as before', () async {
        final urls = await requests((s) async {
          await s.fetchAppStoreVersion('com.example.app');
          await s.fetchPlayStoreVersion('com.example.app');
        });
        expect(urls.map((u) => u.queryParameters), [
          {'bundleId': 'com.example.app'},
          {'id': 'com.example.app'},
        ]);
      });
    });

    test('extracts version from AppStore', () async {
      var dataProviderCallCounter = 0;

      final service = HttpVersionService(
        dataProvider: (_) async {
          dataProviderCallCounter++;
          return appStoreFirefoxOutput;
        },
      );

      expect(
        await service.fetchAppStoreVersion('org.mozilla.ios.Firefox'),
        '162.0',
      );
      expect(
        await service.fetchAppStoreAppId('org.mozilla.ios.Firefox'),
        989804926,
      );

      // make sure there is only one HTTP call made
      expect(dataProviderCallCounter, 1);
    });

    test('returns null when the app is not in the AppStore', () async {
      final service = HttpVersionService(
        dataProvider: (_) async => appStoreEmptyOutput,
      );

      expect(await service.fetchAppStoreVersion('com.example.missing'), isNull);
    });

    group('extracts version from PlayStore', () {
      test('for Firefox', () async {
        final service = HttpVersionService(
          dataProvider: (url) async =>
              url.toString() ==
                  'https://play.google.com/store/apps/details?id=org.mozilla.firefox'
              ? playStoreFirefoxOutput
              : null,
        );

        expect(
          await service.fetchPlayStoreVersion('org.mozilla.firefox'),
          '161.0.1',
        );
      });
    });

    test('fails silently when in production', () async {
      final service = HttpVersionService(
        dataProvider: (_) async => 'invalid HTML',
      )..isInDebugMode = false;

      expect(
        service.fetchPlayStoreVersion('org.mozilla.firefox'),
        completion(null),
      );
    });

    test('fails explicitly when in debug', () async {
      final service = HttpVersionService(
        dataProvider: (_) async => 'invalid HTML',
      )..isInDebugMode = true;

      expect(
        service.fetchPlayStoreVersion('org.mozilla.firefox'),
        throwsA(isA<FormatException>()),
      );
    });

    test('times out slow store requests', () async {
      final service = HttpVersionService(
        dataProvider: (_) => Completer<String?>().future,
        requestTimeout: const Duration(milliseconds: 50),
      );

      await expectLater(
        service.fetchAppStoreVersion('a.b'),
        throwsA(isA<TimeoutException>()),
      );
      await expectLater(
        service.fetchPlayStoreVersion('a.b'),
        throwsA(isA<TimeoutException>()),
      );
    });

    test('empty App Store result returns null and is not cached', () async {
      final responses = [appStoreEmptyOutput, appStoreFirefoxOutput];
      var calls = 0;
      final service = HttpVersionService(
        dataProvider: (_) async => responses[calls++],
      );

      expect(
        await service.fetchAppStoreVersion('org.mozilla.ios.Firefox'),
        isNull,
      );
      expect(
        await service.fetchAppStoreVersion('org.mozilla.ios.Firefox'),
        isNotNull,
      );
      expect(calls, 2);
    });

    test('empty App Store result gives no app id', () async {
      final service = HttpVersionService(
        dataProvider: (_) async => appStoreEmptyOutput,
      );

      expect(await service.fetchAppStoreAppId('a.b'), isNull);
    });

    test(
      're-check sees a new App Store release on the same instance',
      () async {
        String manifest(String version) =>
            '{"resultCount":1,"results":[{"version":"$version","trackId":42}]}';
        final responses = [manifest('1.0.0'), manifest('1.1.0')];
        var calls = 0;
        final service = HttpVersionService(
          dataProvider: (_) async => responses[calls++],
        );

        expect(await service.fetchAppStoreVersion('a.b'), '1.0.0');
        expect(await service.fetchAppStoreVersion('a.b'), '1.1.0');
        expect(await service.fetchAppStoreAppId('a.b'), 42);
        expect(calls, 2); // the app id reused the cached manifest
      },
    );

    test('app id fetches when nothing is cached', () async {
      var calls = 0;
      final service = HttpVersionService(
        dataProvider: (_) async {
          calls++;
          return appStoreFirefoxOutput;
        },
      );

      expect(
        await service.fetchAppStoreAppId('org.mozilla.ios.Firefox'),
        isNotNull,
      );
      expect(calls, 1);
    });
  });
}
