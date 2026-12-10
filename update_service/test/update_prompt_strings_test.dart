import 'package:flutter/widgets.dart' show Locale, TextDirection;
import 'package:flutter_test/flutter_test.dart';
import 'package:update_service/update_service.dart';

void main() {
  group('UpdatePromptStrings.forLocale', () {
    test('falls back to English without a locale', () {
      final strings = UpdatePromptStrings.forLocale(null);

      expect(strings.locale, const Locale('en'));
      expect(strings.requiredTitle, 'Update required');
    });

    test('falls back to English for an unsupported language', () {
      for (final locale in const [Locale('xx'), Locale('he'), Locale('und')]) {
        expect(
          UpdatePromptStrings.forLocale(locale).locale,
          const Locale('en'),
          reason: '$locale',
        );
      }
    });

    test('matches on the language when the country has no variant', () {
      expect(
        UpdatePromptStrings.forLocale(const Locale('de', 'AT')).requiredTitle,
        'Update erforderlich',
      );
      expect(
        UpdatePromptStrings.forLocale(const Locale('en', 'GB')).locale,
        const Locale('en'),
      );
    });

    test('Norwegian: no and nb give Bokmål, nn gives Nynorsk', () {
      for (final code in ['no', 'nb']) {
        final strings = UpdatePromptStrings.forLocale(Locale(code));
        expect(strings.locale, const Locale('nb'), reason: code);
        expect(strings.requiredTitle, 'Oppdatering kreves', reason: code);
      }
      final nynorsk = UpdatePromptStrings.forLocale(const Locale('nn', 'NO'));
      expect(nynorsk.locale, const Locale('nn'));
      expect(nynorsk.laterButton, 'Seinare');
    });

    test('Chinese: Traditional for the Hant script or TW/HK/MO', () {
      const simplified = Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hans',
      );
      const traditional = Locale.fromSubtags(
        languageCode: 'zh',
        scriptCode: 'Hant',
      );
      final cases = {
        const Locale('zh'): simplified,
        const Locale('zh', 'CN'): simplified,
        const Locale('zh', 'TW'): traditional,
        const Locale('zh', 'HK'): traditional,
        const Locale('zh', 'MO'): traditional,
        traditional: traditional,
        const Locale.fromSubtags(
          languageCode: 'zh',
          scriptCode: 'Hans',
          countryCode: 'TW',
        ): simplified,
      };
      cases.forEach((input, expected) {
        expect(
          UpdatePromptStrings.forLocale(input).locale,
          expected,
          reason: '$input',
        );
      });
      expect(UpdatePromptStrings.forLocale(simplified).laterButton, '稍后');
      expect(UpdatePromptStrings.forLocale(traditional).laterButton, '稍後');
    });

    test('Portuguese: Portugal gets European Portuguese, others Brazilian', () {
      expect(
        UpdatePromptStrings.forLocale(const Locale('pt')).locale,
        const Locale('pt', 'BR'),
      );
      expect(
        UpdatePromptStrings.forLocale(const Locale('pt', 'BR')).locale,
        const Locale('pt', 'BR'),
      );
      expect(
        UpdatePromptStrings.forLocale(const Locale('pt', 'PT')).locale,
        const Locale('pt', 'PT'),
      );
      expect(
        UpdatePromptStrings.forLocale(const Locale('pt', 'AO')).locale,
        const Locale('pt', 'PT'),
      );
    });
  });

  test('English text is the copy the example app used', () {
    final strings = UpdatePromptStrings.forLocale(const Locale('en'));

    expect(strings.requiredTitle, 'Update required');
    expect(
      strings.requiredMessage(currentVersion: '1.4.2', newVersion: '2.0.0'),
      'Version 2.0.0 is required to keep using the app. You have 1.4.2.',
    );
    expect(strings.optionalTitle, 'Update available');
    expect(
      strings.optionalMessage(currentVersion: '1.4.2', newVersion: '1.5.0'),
      'Version 1.5.0 is available. You have 1.4.2.',
    );
    expect(strings.updateButton, 'Update');
    expect(strings.laterButton, 'Later');
  });

  test('Arabic reads right to left, the other languages left to right', () {
    for (final locale in UpdatePromptStrings.supportedLocales) {
      expect(
        UpdatePromptStrings.forLocale(locale).textDirection,
        locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        reason: '$locale',
      );
    }
  });

  test('supports the languages the owner asked for', () {
    expect(
      UpdatePromptStrings.supportedLocales,
      containsAll(const [
        Locale('nb'),
        Locale('en'),
        Locale('da'),
        Locale('sv'),
        Locale('de'),
        Locale('fr'),
        Locale('pl'),
        Locale('es'),
      ]),
    );
  });

  test('supported locales are unique', () {
    final locales = UpdatePromptStrings.supportedLocales;
    expect(locales.toSet(), hasLength(locales.length));
  });

  for (final locale in UpdatePromptStrings.supportedLocales) {
    test('$locale is complete', () {
      final strings = UpdatePromptStrings.forLocale(locale);
      expect(strings.locale, locale);

      final texts = {
        'requiredTitle': strings.requiredTitle,
        'optionalTitle': strings.optionalTitle,
        'updateButton': strings.updateButton,
        'laterButton': strings.laterButton,
        'requiredMessage': strings.requiredMessage(
          currentVersion: '1.4.2',
          newVersion: '2.0.0',
        ),
        'optionalMessage': strings.optionalMessage(
          currentVersion: '1.4.2',
          newVersion: '1.5.0',
        ),
      };
      texts.forEach((name, text) {
        expect(text.trim(), isNotEmpty, reason: name);
        expect(text, text.trim(), reason: '$name has stray whitespace');
        expect(text, isNot(contains('{')), reason: '$name has a placeholder');
        // French puts a space before ":"; it must not break, or the colon
        // can wrap onto a line of its own.
        expect(
          text,
          isNot(contains(' :')),
          reason: '$name has a breakable space before a colon',
        );
      });
      expect(
        texts['requiredMessage'],
        allOf(contains('2.0.0'), contains('1.4.2')),
      );
      expect(
        texts['optionalMessage'],
        allOf(contains('1.5.0'), contains('1.4.2')),
      );

      if (locale.languageCode != 'en') {
        expect(strings.requiredTitle, isNot('Update required'));
        expect(strings.optionalTitle, isNot('Update available'));
      }
    });
  }
}
