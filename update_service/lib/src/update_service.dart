import 'dart:async';
import 'dart:developer';

import 'package:flutter/services.dart' show ServicesBinding;
import 'package:update_service/src/internal/app_version.dart';
import 'package:update_service/src/internal/package_info_service.dart';
import 'package:update_service/src/internal/store_country.dart';
import 'package:update_service/src/internal/store_platform.dart';
import 'package:update_service/src/internal/store_version_service.dart';
import 'package:update_service/src/update_status.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url]; returns whether it was opened.
typedef UrlLauncher = Future<bool> Function(Uri url);

/// Checks whether a newer version of the app is published in the App Store
/// (iOS) or on Google Play (Android), and opens the store page.
///
/// ```dart
/// final updateService = UpdateService.createDefault();
/// final status = await updateService.checkStatus(skipUpdate: kDebugMode);
/// ```
///
/// On other platforms (web, desktop) [checkStatus] returns
/// [UpdateStatus.unknown] and [openStore] does nothing.
class UpdateService {
  /// Creates a service from its collaborators. Prefer [createDefault].
  ///
  /// [storeCountry] gives the store country for each request (see
  /// [createDefault]); by default the stores' default country is used.
  UpdateService(
    this._versionService,
    this._packageInfoService,
    this._platform, {
    UrlLauncher? urlLauncher,
    String? Function()? storeCountry,
  }) : _launchUrl = urlLauncher ?? _launchOutsideApp,
       _storeCountry = storeCountry ?? _noCountry;

  /// Creates a service for the current platform that talks to the real stores.
  ///
  /// The App Store rolls a release out country by country, so the service
  /// asks the store of the user's country: [country] if given (a two-letter
  /// code such as `'NO'`), otherwise the region of the device's locale
  /// (`en_GB` gives GB), read at every check. With neither, it asks the
  /// store's default (the US for the App Store). A [country] that isn't two
  /// letters is logged and ignored; one the store doesn't know (such as `IR`)
  /// is logged once, and the store's default is asked instead. In widget
  /// tests, `tester.platformDispatcher.localeTestValue` sets the locale.
  ///
  /// The platform comes from `defaultTargetPlatform`, which is Android in
  /// widget tests: a test that mocks package info and calls [checkStatus]
  /// makes a Google Play request. Pass `skipUpdate: true` in tests.
  factory UpdateService.createDefault({String? country}) {
    if (country != null && parseCountryCode(country) == null) {
      log(
        '[update_service] Ignoring country "$country": expected a two-letter '
        'code such as "NO". Using the device region instead.',
      );
    }
    return UpdateService(
      HttpVersionService(),
      BasePackageInfoService(),
      detectStorePlatform(),
      // The binding's dispatcher is the device's in an app, and the one
      // widget tests control (`tester.platformDispatcher.localeTestValue`).
      // Package info, read before the country, needs the binding anyway.
      storeCountry: () => resolveStoreCountry(
        country: country,
        deviceLocale: ServicesBinding.instance.platformDispatcher.locale,
      ),
    );
  }

  final VersionService _versionService;
  final PackageInfoService _packageInfoService;
  final StorePlatform _platform;
  final UrlLauncher _launchUrl;
  final String? Function() _storeCountry;

  static String? _noCountry() => null;

  /// Compares the installed version with the version published in the store.
  ///
  /// * If [skipUpdate] is `true`, returns [UpdateStatus.upToDate] without
  ///   any network request (e.g. pass `kDebugMode`).
  /// * Returns [UpdateStatus.required] when [forceUpdateVersion] is given, the
  ///   installed version is lower than it, and the published version is equal
  ///   to or higher than it (so users are never sent to a store that doesn't
  ///   have the required version yet).
  /// * Otherwise returns [UpdateStatus.optional] when the published version is
  ///   higher than the installed one, or [UpdateStatus.upToDate] when it isn't.
  /// * Returns [UpdateStatus.unknown] when the status can't be determined:
  ///   no connection, a store request taking longer than 10 seconds, the app
  ///   not found in the store, an unparsable version, or an unsupported
  ///   platform.
  ///
  /// Versions may have one or more numeric parts (`2`, `1.4`, `1.4.2`,
  /// `1.4.2.1`); a `-pre-release` or `+build` suffix is ignored. An invalid
  /// [forceUpdateVersion] is logged and ignored.
  ///
  /// Never throws.
  Future<UpdateStatus> checkStatus({
    bool? skipUpdate,
    String? forceUpdateVersion,
  }) async {
    if (skipUpdate == true) {
      return const UpdateStatus.upToDate();
    }

    try {
      return await _checkStatus(forceUpdateVersion);
    } catch (ex, s) {
      log(
        '[update_service] Failed to check update status',
        error: ex,
        stackTrace: s,
      );
      return const UpdateStatus.unknown();
    }
  }

  Future<UpdateStatus> _checkStatus(String? forceUpdateVersion) async {
    if (_platform == StorePlatform.unsupported) {
      return const UpdateStatus.unknown();
    }

    final localVersion = await _packageInfoService.getAppVersion();
    final packageName = await _packageInfoService.getPackageName();
    if (packageName == null) {
      return const UpdateStatus.unknown();
    }

    final country = _storeCountry();
    final publishedVersion = switch (_platform) {
      StorePlatform.android => await _versionService.fetchPlayStoreVersion(
        packageName,
        country: country,
      ),
      StorePlatform.ios => await _versionService.fetchAppStoreVersion(
        packageName,
        country: country,
      ),
      StorePlatform.unsupported => null,
    };

    if (publishedVersion == null || localVersion == null) {
      return const UpdateStatus.unknown();
    }

    return _computeUpdateStatus(
      localVersion,
      publishedVersion,
      forceUpdateVersion,
    );
  }

  UpdateStatus _computeUpdateStatus(
    String localVersion,
    String publishedVersion,
    String? forceUpdateVersion,
  ) {
    final local = AppVersion.parse(localVersion);
    final published = AppVersion.parse(publishedVersion);
    final force = _parseForceUpdateVersion(forceUpdateVersion);

    if (force != null && local < force && published >= force) {
      return UpdateStatus.required(localVersion, publishedVersion);
    }

    if (local < published) {
      return UpdateStatus.optional(localVersion, publishedVersion);
    }

    return const UpdateStatus.upToDate();
  }

  AppVersion? _parseForceUpdateVersion(String? forceUpdateVersion) {
    if (forceUpdateVersion == null) return null;
    try {
      return AppVersion.parse(forceUpdateVersion);
    } on FormatException catch (ex, s) {
      log(
        'Invalid forceUpdateVersion format',
        error: ex,
        stackTrace: s,
        name: 'UpdateService',
      );
      return null;
    }
  }

  /// Opens this app's page in the store.
  ///
  /// On Android it opens the Google Play app, falling back to the Google Play
  /// website in the browser. On iOS it opens the page in the App Store app.
  /// The page never opens inside your app, so your update dialog can stay on
  /// screen. On other platforms, or if the store page can't be determined
  /// (e.g. offline), it does nothing.
  ///
  /// Never throws; failures are logged.
  void openStore() {
    unawaited(
      _openStore().catchError((Object ex, StackTrace s) {
        log(
          '[update_service] Failed to open the store',
          error: ex,
          stackTrace: s,
        );
      }),
    );
  }

  Future<void> _openStore() async {
    if (_platform == StorePlatform.unsupported) {
      log('[update_service] openStore is not supported on this platform');
      return;
    }

    final packageName = await _packageInfoService.getPackageName();
    if (packageName == null) {
      return;
    }

    switch (_platform) {
      case StorePlatform.android:
        final openedPlayStoreApp = await _launchUrl(
          Uri.parse('market://details?id=$packageName'),
        ).catchError((Object _) => false);
        if (!openedPlayStoreApp) {
          await _launchUrl(
            Uri.parse(
              'https://play.google.com/store/apps/details?id=$packageName',
            ),
          );
        }
      case StorePlatform.ios:
        final appId = await _versionService.fetchAppStoreAppId(
          packageName,
          country: _storeCountry(),
        );
        if (appId == null) {
          return;
        }
        await _launchUrl(
          Uri.parse(
            'https://apps.apple.com/app/${packageName.split('.').last}/id$appId',
          ),
        );
      case StorePlatform.unsupported:
        break; // Returned above.
    }
  }
}

/// Opens [url] in the app that handles it (the App Store, the Play Store or
/// the browser) instead of a browser page inside this app. A page inside the
/// app is presented over it, so the app's own update dialog could hide or
/// block it.
Future<bool> _launchOutsideApp(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);
