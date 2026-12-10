import 'package:flutter_test/flutter_test.dart';
import 'package:update_service/src/internal/app_version.dart';

void main() {
  group('AppVersion.parse', () {
    test('parses 1-4 numeric components', () {
      expect(AppVersion.parse('2').components, [2]);
      expect(AppVersion.parse('162.0').components, [162, 0]);
      expect(AppVersion.parse('1.2.3').components, [1, 2, 3]);
      expect(AppVersion.parse('1.2.3.4').components, [1, 2, 3, 4]);
    });

    test('strips build/pre-release suffixes and whitespace', () {
      expect(AppVersion.parse(' 1.2.3+45 '), AppVersion.parse('1.2.3'));
      expect(AppVersion.parse('2.0.0-beta.1'), AppVersion.parse('2.0.0'));
    });

    test('rejects non-numeric input', () {
      for (final bad in [
        '',
        '   ',
        'abc',
        'Varies with device',
        '1..2',
        'v1.2.3',
        '1.2.x',
      ]) {
        expect(() => AppVersion.parse(bad), throwsFormatException, reason: bad);
      }
    });
  });

  group('AppVersion comparison', () {
    test('missing components count as zero', () {
      expect(AppVersion.parse('1.2'), AppVersion.parse('1.2.0'));
      expect(
        AppVersion.parse('1.2').hashCode,
        AppVersion.parse('1.2.0').hashCode,
      );
      expect(AppVersion.parse('1.2.0.1') > AppVersion.parse('1.2'), isTrue);
    });

    test('compares numerically, not lexically', () {
      expect(AppVersion.parse('1.10.0') > AppVersion.parse('1.9.9'), isTrue);
      expect(AppVersion.parse('2.0') >= AppVersion.parse('1.99.99'), isTrue);
      expect(AppVersion.parse('1.0.0') < AppVersion.parse('1.0.1'), isTrue);
      expect(AppVersion.parse('1.0.0') <= AppVersion.parse('1.0'), isTrue);
    });

    test('toString joins the components', () {
      expect(AppVersion.parse('1.2.3+4').toString(), '1.2.3');
    });
  });
}
