import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:update_service/src/internal/package_info_service.dart';
import 'package:update_service/src/internal/store_platform.dart';
import 'package:update_service/src/internal/store_version_service.dart';
import 'package:update_service/src/update_service.dart';
import 'package:update_service/src/update_status.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

void main() async {
  group('UpdateService', () {
    for (final platform in [StorePlatform.ios, StorePlatform.android]) {
      group('on ${platform.name}', () {
        test('detects required update if forceUpdateVersion is set', () async {
          final service = _createUpdateService(
            localVersion: '1.9.0',
            publishedVersion: '2.0.0',
            platform: platform,
          );

          expect(
            await service.checkStatus(forceUpdateVersion: '1.9.5'),
            UpdateStatus.required('1.9.0', '2.0.0'),
          );
        });

        test(
          'detects optional if forceUpdateVersion is invalid -> contrinue as optional',
          () async {
            final service = _createUpdateService(
              localVersion: '1.9.0',
              publishedVersion: '2.0.0',
              platform: platform,
            );

            expect(
              await service.checkStatus(forceUpdateVersion: 'abc'),
              UpdateStatus.optional('1.9.0', '2.0.0'),
            );
          },
        );

        test(
          'detects upToDate if forceUpdateVersion is lower then local and published',
          () async {
            final service = _createUpdateService(
              localVersion: '1.9.0',
              publishedVersion: '1.9.0',
              platform: platform,
            );

            expect(
              await service.checkStatus(forceUpdateVersion: '1.8.0'),
              UpdateStatus.upToDate(),
            );
          },
        );

        test(
          'detects require if forceUpdateVersion is higher then local but lower published',
          () async {
            final service = _createUpdateService(
              localVersion: '1.9.0',
              publishedVersion: '2.9.0',
              platform: platform,
            );

            expect(
              await service.checkStatus(forceUpdateVersion: '2.0.0'),
              UpdateStatus.required('1.9.0', '2.9.0'),
            );
          },
        );

        test(
          'detects optional if forceUpdateVersion is null and major version is higher',
          () async {
            final service = _createUpdateService(
              localVersion: '1.0.0',
              publishedVersion: '2.0.0',
              platform: platform,
            );

            expect(
              await service.checkStatus(forceUpdateVersion: null),
              UpdateStatus.optional('1.0.0', '2.0.0'),
            );
          },
        );

        test('detects optional update when minor version is higher', () async {
          final service = _createUpdateService(
            localVersion: '1.3.0',
            publishedVersion: '1.4.0',
            platform: platform,
          );

          expect(
            await service.checkStatus(),
            UpdateStatus.optional('1.3.0', '1.4.0'),
          );
        });

        test('detects optional update when patch version is higher', () async {
          final service = _createUpdateService(
            localVersion: '1.3.0',
            publishedVersion: '1.3.1',
            platform: platform,
          );

          expect(
            await service.checkStatus(),
            UpdateStatus.optional('1.3.0', '1.3.1'),
          );
        });

        test(
          'detects optional update when minor (two digits) version is higher',
          () async {
            final service = _createUpdateService(
              localVersion: '1.9.9',
              publishedVersion: '1.10.0',
              platform: platform,
            );

            expect(
              await service.checkStatus(),
              UpdateStatus.optional('1.9.9', '1.10.0'),
            );
          },
        );

        test('returns upToDate when versions are equal', () async {
          final service = _createUpdateService(
            localVersion: '1.3.0',
            publishedVersion: '1.3.0',
            platform: platform,
          );

          expect(await service.checkStatus(), UpdateStatus.upToDate());
        });

        test('returns upToDate when published minor is lower', () async {
          final service = _createUpdateService(
            localVersion: '1.3.0',
            publishedVersion: '1.2.0',
            platform: platform,
          );

          expect(await service.checkStatus(), UpdateStatus.upToDate());
        });

        test('returns upToDate when published patch is lower', () async {
          final service = _createUpdateService(
            localVersion: '1.3.1',
            publishedVersion: '1.3.0',
            platform: platform,
          );

          expect(await service.checkStatus(), UpdateStatus.upToDate());
        });

        test(
          'returns upToDate when published minor is lower but patch is higher',
          () async {
            final service = _createUpdateService(
              localVersion: '1.3.0',
              publishedVersion: '1.2.1',
              platform: platform,
            );

            expect(await service.checkStatus(), UpdateStatus.upToDate());
          },
        );

        test('returns unknown when version string is malformed', () async {
          final service = _createUpdateService(
            localVersion: '1.3.0',
            publishedVersion: 'broken version string',
            platform: platform,
          );

          expect(await service.checkStatus(), UpdateStatus.unknown());
        });

        test('detects optional update for two-part versions', () async {
          final service = _createUpdateService(
            localVersion: '161.0',
            publishedVersion: '162.0',
            platform: platform,
          );

          expect(
            await service.checkStatus(),
            UpdateStatus.optional('161.0', '162.0'),
          );
        });

        test('detects optional update for four-part versions', () async {
          final service = _createUpdateService(
            localVersion: '1.2.3',
            publishedVersion: '1.2.3.1',
            platform: platform,
          );

          expect(
            await service.checkStatus(),
            UpdateStatus.optional('1.2.3', '1.2.3.1'),
          );
        });

        test(
          'returns unknown when the store says "Varies with device"',
          () async {
            final service = _createUpdateService(
              localVersion: '1.3.0',
              publishedVersion: 'Varies with device',
              platform: platform,
            );

            expect(await service.checkStatus(), UpdateStatus.unknown());
          },
        );

        test('never requires an update the store does not have yet', () async {
          final service = _createUpdateService(
            localVersion: '1.0.0',
            publishedVersion: '2.0.0',
            platform: platform,
          );

          expect(
            await service.checkStatus(forceUpdateVersion: '3.0.0'),
            UpdateStatus.optional('1.0.0', '2.0.0'),
          );
        });

        test('accepts a two-part forceUpdateVersion', () async {
          final service = _createUpdateService(
            localVersion: '1.9.0',
            publishedVersion: '2.0',
            platform: platform,
          );

          expect(
            await service.checkStatus(forceUpdateVersion: '2.0'),
            UpdateStatus.required('1.9.0', '2.0'),
          );
        });
      });
    }

    test('on unsupported platforms returns unknown', () async {
      final service = _createUpdateService(
        localVersion: '1.3.0',
        publishedVersion: '1.4.0',
        platform: StorePlatform.unsupported,
      );

      expect(await service.checkStatus(), UpdateStatus.unknown());
    });

    test('detects an optional update from a real App Store response', () async {
      final appStoreFirefoxFixture = File(
        'test/fixtures/appstore_firefox.json',
      ).readAsStringSync();
      final service = UpdateService(
        HttpVersionService(dataProvider: (_) async => appStoreFirefoxFixture),
        MockPackageInfoService('161.0'),
        StorePlatform.ios,
      );

      expect(
        await service.checkStatus(),
        UpdateStatus.optional('161.0', '162.0'),
      );
    });

    test('returns unknown when the store lookup throws', () async {
      final service = UpdateService(
        MockFetchVersionService('1.4.0', throwOnFetch: true),
        MockPackageInfoService('1.3.0'),
        StorePlatform.ios,
      );

      expect(await service.checkStatus(), UpdateStatus.unknown());
    });
  });

  group('store country', () {
    for (final platform in [StorePlatform.ios, StorePlatform.android]) {
      test('checkStatus asks the store country on ${platform.name}', () async {
        final versions = MockFetchVersionService('2.0.0');
        var country = 'NO';
        final service = UpdateService(
          versions,
          MockPackageInfoService('1.0.0'),
          platform,
          storeCountry: () => country,
        );

        await service.checkStatus();
        country = 'SE'; // e.g. the user changed the device region
        await service.checkStatus();

        expect(versions.countries, ['NO', 'SE']);
      });
    }

    test('openStore looks up the App Store app id in that country', () async {
      final versions = MockFetchVersionService('2.0.0', appId: 1464552726);
      UpdateService(
        versions,
        MockPackageInfoService('1.0.0'),
        StorePlatform.ios,
        urlLauncher: (_) async => true,
        storeCountry: () => 'NO',
      ).openStore();
      await pumpEventQueue();

      expect(versions.countries, ['NO']);
    });
  });

  group('UpdateService.openStore', () {
    Future<List<Uri>> openStore(
      StorePlatform platform, {
      int? appId,
      bool throwOnFetch = false,
      bool marketResult = true,
      bool marketThrows = false,
    }) async {
      final launcher = RecordingLauncher(
        marketResult: marketResult,
        marketThrows: marketThrows,
      );
      UpdateService(
        MockFetchVersionService(
          '2.0.0',
          appId: appId,
          throwOnFetch: throwOnFetch,
        ),
        MockPackageInfoService('1.0.0'),
        platform,
        urlLauncher: launcher.call,
      ).openStore();
      await pumpEventQueue();
      return launcher.launched;
    }

    final market = Uri.parse('market://details?id=test.package.name');
    final playWeb = Uri.parse(
      'https://play.google.com/store/apps/details?id=test.package.name',
    );

    test('opens the Play Store app on Android', () async {
      expect(await openStore(StorePlatform.android), [market]);
    });

    test(
      'falls back to the Play Store website when the app does not open',
      () async {
        expect(await openStore(StorePlatform.android, marketResult: false), [
          market,
          playWeb,
        ]);
        expect(await openStore(StorePlatform.android, marketThrows: true), [
          market,
          playWeb,
        ]);
      },
    );

    test('opens the App Store page on iOS', () async {
      expect(await openStore(StorePlatform.ios, appId: 1464552726), [
        Uri.parse('https://apps.apple.com/app/name/id1464552726'),
      ]);
    });

    test('does nothing on iOS when the app is not in the App Store', () async {
      expect(await openStore(StorePlatform.ios, appId: null), isEmpty);
    });

    test('does nothing and does not throw on iOS when offline', () async {
      expect(await openStore(StorePlatform.ios, throwOnFetch: true), isEmpty);
    });

    test('does nothing and does not throw on unsupported platforms', () async {
      expect(await openStore(StorePlatform.unsupported), isEmpty);
    });

    test('does not read the package info on unsupported platforms', () async {
      final packageInfo = CountingPackageInfoService();

      UpdateService(
        MockFetchVersionService('2.0.0'),
        packageInfo,
        StorePlatform.unsupported,
        urlLauncher: (_) async => true,
      ).openStore();
      await pumpEventQueue();

      expect(packageInfo.reads, 0);
    });

    // An in-app browser page is presented over the app, so it can end up
    // behind (or be blocked by) the app's own update dialog.
    group('with the default launcher', () {
      late UrlLauncherPlatform original;
      late FakeUrlLauncherPlatform fake;

      setUp(() {
        original = UrlLauncherPlatform.instance;
        fake = FakeUrlLauncherPlatform();
        UrlLauncherPlatform.instance = fake;
      });

      tearDown(() => UrlLauncherPlatform.instance = original);

      Future<void> openStoreWithDefaultLauncher(StorePlatform platform) async {
        UpdateService(
          MockFetchVersionService('2.0.0', appId: 1464552726),
          MockPackageInfoService('1.0.0'),
          platform,
        ).openStore();
        await pumpEventQueue();
      }

      test('opens the App Store app on iOS, not an in-app page', () async {
        await openStoreWithDefaultLauncher(StorePlatform.ios);

        expect(fake.launches, [
          (url: 'https://apps.apple.com/app/name/id1464552726', inApp: false),
        ]);
      });

      test('opens the Play Store website outside the app when the Play Store app '
          'does not open', () async {
        fake.result = (url) => !url.startsWith('market:');

        await openStoreWithDefaultLauncher(StorePlatform.android);

        expect(fake.launches, [
          (url: 'market://details?id=test.package.name', inApp: false),
          (
            url:
                'https://play.google.com/store/apps/details?id=test.package.name',
            inApp: false,
          ),
        ]);
      });
    });
  });
}

/// Records what `url_launcher` asks the platform to open, and how.
class FakeUrlLauncherPlatform extends UrlLauncherPlatform
    with MockPlatformInterfaceMixin {
  final launches = <({String url, bool inApp})>[];
  bool Function(String url) result = (_) => true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  Future<bool> launch(
    String url, {
    required bool useSafariVC,
    required bool useWebView,
    required bool enableJavaScript,
    required bool enableDomStorage,
    required bool universalLinksOnly,
    required Map<String, String> headers,
    String? webOnlyWindowName,
  }) async {
    launches.add((url: url, inApp: useSafariVC || useWebView));
    return result(url);
  }
}

UpdateService _createUpdateService({
  required String localVersion,
  required String publishedVersion,
  required StorePlatform platform,
}) => UpdateService(
  MockFetchVersionService(publishedVersion),
  MockPackageInfoService(localVersion),
  platform,
);

class MockPackageInfoService extends PackageInfoService {
  MockPackageInfoService(this.version);

  final String version;

  @override
  Future<String?> getAppVersion() async => version;

  @override
  Future<String?> getPackageName() async => 'test.package.name';
}

class CountingPackageInfoService extends PackageInfoService {
  int reads = 0;

  @override
  Future<String?> getAppVersion() async {
    reads++;
    return '1.0.0';
  }

  @override
  Future<String?> getPackageName() async {
    reads++;
    return 'test.package.name';
  }
}

class MockFetchVersionService implements VersionService {
  MockFetchVersionService(
    this.version, {
    this.appId,
    this.throwOnFetch = false,
  });

  final String version;
  final int? appId;
  final bool throwOnFetch;

  Future<T> _respond<T>(T value) async {
    if (throwOnFetch) throw StateError('offline');
    return value;
  }

  /// The `country` of every store request, in order.
  final countries = <String?>[];

  @override
  Future<String?> fetchPlayStoreVersion(String packageName, {String? country}) {
    countries.add(country);
    return _respond(version);
  }

  @override
  Future<String?> fetchAppStoreVersion(String packageName, {String? country}) {
    countries.add(country);
    return _respond(version);
  }

  @override
  Future<int?> fetchAppStoreAppId(String packageName, {String? country}) {
    countries.add(country);
    return _respond(appId);
  }
}

class RecordingLauncher {
  RecordingLauncher({this.marketResult = true, this.marketThrows = false});

  final bool marketResult;
  final bool marketThrows;
  final launched = <Uri>[];

  Future<bool> call(Uri url) async {
    launched.add(url);
    if (url.scheme != 'market') return true;
    if (marketThrows) throw StateError('no Play Store app');
    return marketResult;
  }
}
