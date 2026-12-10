/// @docImport 'update_status.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Locale, TextDirection;
import 'package:update_service/src/internal/prompt_translations.dart';

/// Ready-made, translated text for update prompts: titles, messages and
/// button labels for a required and an optional update.
///
/// The package doesn't show any UI; use these strings in your own dialog.
/// Pass your app's locale, and English is used when the locale is `null` or
/// not supported:
///
/// ```dart
/// final strings = UpdatePromptStrings.forLocale(
///   Localizations.localeOf(context),
/// );
/// status.whenOrNull(
///   optional: (currentVersion, newVersion) => showDialog<void>(
///     context: context,
///     builder: (context) => AlertDialog(
///       title: Text(strings.optionalTitle),
///       content: Text(strings.optionalMessage(
///         currentVersion: currentVersion,
///         newVersion: newVersion,
///       )),
///       // actions: strings.laterButton, strings.updateButton
///     ),
///   ),
/// );
/// ```
@immutable
class UpdatePromptStrings {
  const UpdatePromptStrings._(this.locale, this._text);

  /// The text for [locale], or English if [locale] is `null` or not in
  /// [supportedLocales].
  ///
  /// The language decides, so `de_AT` gets German, with two exceptions:
  /// Chinese uses Traditional characters for the `Hant` script and for
  /// Taiwan, Hong Kong and Macao (Simplified otherwise), and Portuguese uses
  /// European Portuguese for Portugal and the African Portuguese-speaking
  /// countries (Brazilian otherwise). `no` is treated as Norwegian Bokmål.
  factory UpdatePromptStrings.forLocale(Locale? locale) {
    final resolved = _resolve(locale);
    return UpdatePromptStrings._(
      resolved,
      promptTranslations[resolved.toLanguageTag()]!,
    );
  }

  /// The locales with their own text.
  static const List<Locale> supportedLocales = [
    _english,
    Locale('nb'),
    Locale('nn'),
    Locale('da'),
    Locale('sv'),
    Locale('fi'),
    Locale('de'),
    Locale('fr'),
    Locale('es'),
    Locale('it'),
    _brazilianPortuguese,
    _europeanPortuguese,
    Locale('nl'),
    Locale('pl'),
    Locale('cs'),
    Locale('uk'),
    Locale('ru'),
    Locale('tr'),
    Locale('ar'),
    Locale('hi'),
    Locale('id'),
    Locale('vi'),
    Locale('ja'),
    Locale('ko'),
    _simplifiedChinese,
    _traditionalChinese,
  ];

  static const _english = Locale('en');
  static const _brazilianPortuguese = Locale('pt', 'BR');
  static const _europeanPortuguese = Locale('pt', 'PT');
  static const _simplifiedChinese = Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hans',
  );
  static const _traditionalChinese = Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hant',
  );
  static const _traditionalChineseRegions = {'TW', 'HK', 'MO'};
  static const _europeanPortugueseRegions = {
    'PT',
    'AO',
    'MZ',
    'CV',
    'GW',
    'ST',
    'TL',
  };

  static Locale _resolve(Locale? locale) {
    if (locale == null) return _english;
    switch (locale.languageCode) {
      case 'no':
        return const Locale('nb');
      case 'zh':
        final script =
            locale.scriptCode ??
            (_traditionalChineseRegions.contains(locale.countryCode)
                ? 'Hant'
                : 'Hans');
        return script == 'Hant' ? _traditionalChinese : _simplifiedChinese;
      case 'pt':
        return _europeanPortugueseRegions.contains(locale.countryCode)
            ? _europeanPortuguese
            : _brazilianPortuguese;
    }
    final language = Locale(locale.languageCode);
    return supportedLocales.contains(language) ? language : _english;
  }

  /// The locale of this text: one of [supportedLocales].
  final Locale locale;

  final PromptTranslation _text;

  /// The direction this text reads in: [TextDirection.rtl] for Arabic,
  /// [TextDirection.ltr] for the other languages.
  ///
  /// Your app's `Directionality` already matches when the prompt uses the
  /// app's own locale. If the prompt's language can differ, wrap the prompt
  /// in a `Directionality` with this direction.
  TextDirection get textDirection =>
      _rightToLeftLanguages.contains(locale.languageCode)
      ? TextDirection.rtl
      : TextDirection.ltr;

  static const _rightToLeftLanguages = {'ar', 'fa', 'he', 'ur'};

  /// Title for an [UpdateRequired] prompt, e.g. "Update required".
  String get requiredTitle => _text.requiredTitle;

  /// Message for an [UpdateRequired] prompt, e.g. "Version 2.0.0 is required
  /// to keep using the app. You have 1.4.2."
  String requiredMessage({
    required String currentVersion,
    required String newVersion,
  }) => _fill(_text.requiredMessage, currentVersion, newVersion);

  /// Title for an [UpdateOptional] prompt, e.g. "Update available".
  String get optionalTitle => _text.optionalTitle;

  /// Message for an [UpdateOptional] prompt, e.g. "Version 1.5.0 is
  /// available. You have 1.4.2."
  String optionalMessage({
    required String currentVersion,
    required String newVersion,
  }) => _fill(_text.optionalMessage, currentVersion, newVersion);

  /// Label for the button that opens the store, e.g. "Update".
  String get updateButton => _text.updateButton;

  /// Label for the button that postpones an optional update, e.g. "Later".
  String get laterButton => _text.laterButton;

  static String _fill(
    String template,
    String currentVersion,
    String newVersion,
  ) => template
      .replaceAll('{currentVersion}', currentVersion)
      .replaceAll('{newVersion}', newVersion);

  @override
  String toString() => 'UpdatePromptStrings($locale)';
}
