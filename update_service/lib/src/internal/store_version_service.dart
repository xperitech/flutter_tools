import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:html/parser.dart';
import 'package:http/http.dart' as http;

const _playStoreBaseUrl = 'https://play.google.com/store/apps/details';
const _appStoreBaseUrl = 'https://itunes.apple.com/lookup';

/// Looks up the version published in a store.
///
/// `country` is the store's country as an upper-case two-letter code
/// (`NO`); `null` asks the store's default (the US for the App Store).
abstract class VersionService {
  /// The version published on Google Play, or `null` if unavailable.
  Future<String?> fetchPlayStoreVersion(String packageName, {String? country});

  /// The version published in the App Store, or `null` if unavailable.
  Future<String?> fetchAppStoreVersion(String packageName, {String? country});

  /// The App Store app id (`trackId`), or `null` if unavailable.
  Future<int?> fetchAppStoreAppId(String packageName, {String? country});
}

/// Fetches the body at a URL; `null` for a non-200 response, except that a
/// 400 (Bad Request) throws [BadRequestException].
typedef DataProvider = Future<String?> Function(Uri url);

/// A store answered 400 (Bad Request), as it does for a country it has no
/// store for.
class BadRequestException implements Exception {
  /// Creates the exception for [url].
  const BadRequestException(this.url);

  /// The rejected request.
  final Uri url;

  @override
  String toString() => 'BadRequestException: $url';
}

Future<String?> _networkDataProvider(Uri url) async {
  final response = await http.get(url);
  if (response.statusCode == 400) throw BadRequestException(url);
  return response.statusCode == 200 ? response.body : null;
}

/// [VersionService] backed by the iTunes lookup API and the Google Play
/// details page.
///
/// Every request is limited to [requestTimeout]; a slower request throws a
/// `TimeoutException`.
class HttpVersionService implements VersionService {
  /// Creates the service. [dataProvider] exists for testing.
  HttpVersionService({
    this.dataProvider = _networkDataProvider,
    this.requestTimeout = const Duration(seconds: 10),
  });

  /// Performs the HTTP GET requests.
  final DataProvider dataProvider;

  /// Maximum duration of a single store request.
  final Duration requestTimeout;

  /// Whether a Play Store parsing failure throws (debug) instead of
  /// returning `null` (release). Overridable for testing.
  @visibleForTesting
  bool isInDebugMode = kDebugMode;

  // The latest usable App Store lookup result. Refreshed by every
  // [fetchAppStoreVersion] so a re-check sees new releases; reused by
  // [fetchAppStoreAppId] so a check followed by `openStore` makes one request.
  Map<String, dynamic>? _cachedAppStoreApp;

  // Countries a store rejected, as "host/country".
  final _rejectedCountries = <String>{};

  Future<String?> _get(Uri url) => dataProvider(url).timeout(requestTimeout);

  /// GETs `url(country)`. If the store rejects [country] (HTTP 400), logs it
  /// once and asks the store's default instead, now and on later requests.
  Future<String?> _getInCountry(
    Uri Function(String? country) url,
    String? country,
  ) async {
    if (country != null) {
      final countryUrl = url(country);
      final key = '${countryUrl.host}/$country';
      if (!_rejectedCountries.contains(key)) {
        try {
          return await _get(countryUrl);
        } on BadRequestException {
          _rejectedCountries.add(key);
          log(
            '[update_service] ${countryUrl.host} has no store for country '
            '"$country"; asking its default store instead.',
          );
        }
      }
    }
    return _get(url(null));
  }

  @override
  Future<String?> fetchPlayStoreVersion(
    String packageName, {
    String? country,
  }) async {
    final response = await _getInCountry(
      (country) => Uri.parse(
        _playStoreBaseUrl,
      ).replace(queryParameters: {'id': packageName, 'gl': ?country}),
      country,
    );
    if (response != null) {
      return _extractVersionFromHtml(response);
    }

    return null;
  }

  String? _extractVersionFromHtml(String response) {
    final document = parse(response);
    final scripts = document
        .getElementsByTagName('script')
        .map((e) => e.innerHtml);

    for (final script in scripts) {
      try {
        // there's some javascript code surrounding the data we are
        // interested in, so remove it
        const prefixPart = 'data:';
        const suffixString = ', sideChannel: {}});';
        final json = script.substring(
          script.indexOf(prefixPart) + prefixPart.length,
          script.length - suffixString.length,
        );
        final data = jsonDecode(json);

        // these indexes may change in the future, to get them paste [data]
        // into a json file, open that file in IntelliJ IDEA, focus on version
        // string and write down indexes from breadcrumbs
        // https://www.jetbrains.com/help/idea/settings-editor-breadcrumbs.html
        final version = data[1][2][140][0][0][0];
        return version;
      } catch (ex) {
        continue;
      }
    }

    if (isInDebugMode) {
      throw const FormatException(
        "[HttpVersionService] Failed to extract version from Play Store's HTML",
      );
    } else {
      return null;
    }
  }

  @override
  Future<String?> fetchAppStoreVersion(
    String packageName, {
    String? country,
  }) async {
    final app = await _fetchAppStoreApp(packageName, country);
    if (app != null) {
      _cachedAppStoreApp = app;
    }
    return app?['version'] as String?;
  }

  @override
  Future<int?> fetchAppStoreAppId(String packageName, {String? country}) async {
    // The app id is the same in every country, so a cached result from any
    // country will do, and if the country's store doesn't list the app, the
    // default store's id still opens the right page.
    final app = _cachedAppStoreApp ??=
        await _fetchAppStoreApp(packageName, country) ??
        (country == null ? null : await _fetchAppStoreApp(packageName, null));
    return app?['trackId'] as int?;
  }

  /// The first lookup result, or `null` if the request failed or the app
  /// isn't in the store.
  Future<Map<String, dynamic>?> _fetchAppStoreApp(
    String packageName,
    String? country,
  ) async {
    final response = await _getInCountry(
      (country) => Uri.parse(_appStoreBaseUrl).replace(
        queryParameters: {
          'bundleId': packageName,
          'country': ?country?.toLowerCase(),
        },
      ),
      country,
    );
    if (response == null) {
      return null;
    }

    final results = (jsonDecode(response) as Map<String, dynamic>)['results'];
    if (results is! List || results.isEmpty) {
      return null;
    }
    return results.first as Map<String, dynamic>;
  }
}
