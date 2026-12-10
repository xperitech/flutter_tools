import 'package:flutter_test/flutter_test.dart';
import 'package:update_service/update_service.dart';

// Guards the public UpdateStatus API: when/map/copyWith/equality/toString are
// source compatible with 2.0.0 (freezed-generated); 3.0.0 made it sealed.
// Only the public barrel may be imported here.
void main() {
  group('UpdateStatus 2.0.0 API compatibility', () {
    const req = UpdateStatus.required('1.0.0', '2.0.0');
    const opt = UpdateStatus.optional('1.0.0', '1.1.0');
    const upToDate = UpdateStatus.upToDate();
    const unknown = UpdateStatus.unknown();
    const all = [req, opt, upToDate, unknown];

    test('subclass types and constructors', () {
      expect(req, isA<UpdateRequired>());
      expect(opt, isA<UpdateOptional>());
      expect(upToDate, isA<UpdateUpToDate>());
      expect(unknown, isA<UpdateUnknown>());
      expect(const UpdateRequired('1.0.0', '2.0.0'), req);
      expect(const UpdateOptional('1.0.0', '1.1.0'), opt);
      expect(const UpdateUpToDate(), upToDate);
      expect(const UpdateUnknown(), unknown);
    });

    test('fields', () {
      final r = req as UpdateRequired;
      expect([r.currentVersion, r.newVersion], ['1.0.0', '2.0.0']);
      final o = opt as UpdateOptional;
      expect([o.currentVersion, o.newVersion], ['1.0.0', '1.1.0']);
    });

    test('value equality and hashCode', () {
      // Non-const on purpose: proves value equality, not canonicalization.
      final a = UpdateStatus.required('1', '2');
      final b = UpdateStatus.required('1', '2');
      expect(identical(a, b), isFalse);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(UpdateStatus.required('1', '3')));
      expect(a, isNot(UpdateStatus.optional('1', '2')));
      expect(upToDate, isNot(unknown));
    });

    test('toString matches 2.0.0', () {
      expect(
        req.toString(),
        'UpdateStatus.required(currentVersion: 1.0.0, newVersion: 2.0.0)',
      );
      expect(
        opt.toString(),
        'UpdateStatus.optional(currentVersion: 1.0.0, newVersion: 1.1.0)',
      );
      expect(upToDate.toString(), 'UpdateStatus.upToDate()');
      expect(unknown.toString(), 'UpdateStatus.unknown()');
    });

    test('copyWith', () {
      expect(
        (req as UpdateRequired).copyWith(newVersion: '3.0.0'),
        const UpdateStatus.required('1.0.0', '3.0.0'),
      );
      expect(
        (opt as UpdateOptional).copyWith(currentVersion: '0.9.0'),
        const UpdateStatus.optional('0.9.0', '1.1.0'),
      );
      expect(req.copyWith(), req);
    });

    test('when routes each status to its callback', () {
      String describe(UpdateStatus s) => s.when(
        required: (current, latest) => 'required $current $latest',
        optional: (current, latest) => 'optional $current $latest',
        upToDate: () => 'upToDate',
        unknown: () => 'unknown',
      );
      expect(all.map(describe), [
        'required 1.0.0 2.0.0',
        'optional 1.0.0 1.1.0',
        'upToDate',
        'unknown',
      ]);
    });

    test('whenOrNull returns null for an absent callback', () {
      String? describe(UpdateStatus s) => s.whenOrNull(
        required: (current, latest) => 'required $current $latest',
        upToDate: () => 'upToDate',
      );
      expect(all.map(describe), [
        'required 1.0.0 2.0.0',
        null,
        'upToDate',
        null,
      ]);
    });

    test('maybeWhen falls back to orElse', () {
      String describe(UpdateStatus s) => s.maybeWhen(
        optional: (current, latest) => 'optional $current $latest',
        unknown: () => 'unknown',
        orElse: () => 'else',
      );
      expect(all.map(describe), [
        'else',
        'optional 1.0.0 1.1.0',
        'else',
        'unknown',
      ]);
    });

    test('map passes the typed instance', () {
      Object describe(UpdateStatus s) => s.map(
        required: (UpdateRequired v) => v,
        optional: (UpdateOptional v) => v,
        upToDate: (UpdateUpToDate v) => v,
        unknown: (UpdateUnknown v) => v,
      );
      expect(all.map(describe), all);
    });

    test('mapOrNull returns null for an absent callback', () {
      String? describe(UpdateStatus s) => s.mapOrNull(
        required: (UpdateRequired v) => 'required ${v.newVersion}',
        unknown: (UpdateUnknown v) => 'unknown',
      );
      expect(all.map(describe), ['required 2.0.0', null, null, 'unknown']);
    });

    test('maybeMap falls back to orElse', () {
      String describe(UpdateStatus s) => s.maybeMap(
        optional: (UpdateOptional v) => 'optional ${v.newVersion}',
        upToDate: (UpdateUpToDate v) => 'upToDate',
        orElse: () => 'else',
      );
      expect(all.map(describe), ['else', 'optional 1.1.0', 'upToDate', 'else']);
    });

    // 3.0.0: UpdateStatus is sealed, so a switch needs no default and the
    // analyzer reports a missing case.
    test('switch covering every status needs no default', () {
      String label(UpdateStatus s) => switch (s) {
        UpdateRequired(:final newVersion) => 'required $newVersion',
        UpdateOptional(:final newVersion) => 'optional $newVersion',
        UpdateUpToDate() => 'upToDate',
        UpdateUnknown() => 'unknown',
      };
      expect(all.map(label), [
        'required 2.0.0',
        'optional 1.1.0',
        'upToDate',
        'unknown',
      ]);
    });

    test('switch expression with wildcard fallback', () {
      String label(UpdateStatus s) => switch (s) {
        UpdateRequired() => 'required',
        UpdateOptional() => 'optional',
        _ => 'other',
      };
      expect(all.map(label), ['required', 'optional', 'other', 'other']);
    });
  });
}
