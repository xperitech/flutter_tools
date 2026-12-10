import 'package:flutter/widgets.dart' show Locale;

/// The store country for a request, as an upper-case ISO 3166-1 two-letter
/// code: [country] if it is one, otherwise the region of [deviceLocale] if it
/// is one, otherwise `null` (the store's default; the US for the App Store).
///
/// Regions that aren't countries, such as `419` (Latin America), count as no
/// region.
String? resolveStoreCountry({String? country, required Locale deviceLocale}) =>
    parseCountryCode(country) ?? parseCountryCode(deviceLocale.countryCode);

/// [code] in upper case if it is two ASCII letters, otherwise `null`.
///
/// `UK` becomes `GB`, the code the stores use for the United Kingdom.
String? parseCountryCode(String? code) {
  if (code == null || !_countryCode.hasMatch(code)) return null;
  final upper = code.toUpperCase();
  return upper == 'UK' ? 'GB' : upper;
}

final _countryCode = RegExp(r'^[A-Za-z]{2}$');
