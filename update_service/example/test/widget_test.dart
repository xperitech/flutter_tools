import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:update_service/update_service.dart';
import 'package:update_service_example/main.dart';

class _FakeUpdateService implements UpdateService {
  _FakeUpdateService([this.status = const UpdateStatus.unknown()]);

  final UpdateStatus status;
  int openStoreCalls = 0;

  @override
  Future<UpdateStatus> checkStatus({
    bool? skipUpdate,
    String? forceUpdateVersion,
  }) async => status;

  @override
  void openStore() => openStoreCalls++;
}

/// An app with a button that calls [showUpdatePrompt] with [status] and
/// [locale].
Widget _promptLauncher(UpdateStatus status, {Locale? locale}) => MaterialApp(
  home: Builder(
    builder: (context) => TextButton(
      onPressed: () =>
          showUpdatePrompt(context, status, onUpdate: () {}, locale: locale),
      child: const Text('show'),
    ),
  ),
);

void main() {
  testWidgets('required prompt has only Update and cannot be dismissed', (
    tester,
  ) async {
    final fake = _FakeUpdateService();
    await tester.pumpWidget(UpdateExampleApp(updateService: fake));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Preview required update'));
    await tester.pumpAndSettle();
    expect(find.text('Update required'), findsOneWidget);
    expect(
      find.text(
        'Version 2.0.0 is required to keep using the app. You have 1.4.2.',
      ),
      findsOneWidget,
    );
    expect(find.text('Later'), findsNothing);

    await tester.tapAt(const Offset(10, 10)); // the barrier
    await tester.pumpAndSettle();
    expect(find.text('Update required'), findsOneWidget);

    await tester.binding.handlePopRoute(); // system back
    await tester.pumpAndSettle();
    expect(find.text('Update required'), findsOneWidget);

    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(fake.openStoreCalls, 1);
    expect(find.text('Update required'), findsOneWidget);
  });

  testWidgets('optional prompt can be postponed', (tester) async {
    final fake = _FakeUpdateService();
    await tester.pumpWidget(UpdateExampleApp(updateService: fake));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Preview optional update'));
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsOneWidget);
    expect(
      find.text('Version 1.5.0 is available. You have 1.4.2.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('Update available'), findsNothing);
    expect(fake.openStoreCalls, 0);
  });

  testWidgets('optional prompt opens the store on Update', (tester) async {
    final fake = _FakeUpdateService();
    await tester.pumpWidget(UpdateExampleApp(updateService: fake));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Preview optional update'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(fake.openStoreCalls, 1);
    expect(find.text('Update available'), findsNothing);
  });

  testWidgets('shows the real check result', (tester) async {
    await tester.pumpWidget(
      UpdateExampleApp(updateService: _FakeUpdateService()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Store check: unknown'), findsOneWidget);
  });

  testWidgets('prompts on launch when the check finds an update', (
    tester,
  ) async {
    await tester.pumpWidget(
      UpdateExampleApp(
        updateService: _FakeUpdateService(
          const UpdateStatus.optional('1.4.2', '1.6.0'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Store check: optional'), findsOneWidget);
    expect(
      find.text('Version 1.6.0 is available. You have 1.4.2.'),
      findsOneWidget,
    );
  });

  testWidgets('prompt is in the passed locale', (tester) async {
    await tester.pumpWidget(
      _promptLauncher(
        const UpdateStatus.optional('1.4.2', '1.5.0'),
        locale: const Locale('nb'),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();

    expect(find.text('Oppdatering tilgjengelig'), findsOneWidget);
    expect(
      find.text('Versjon 1.5.0 er tilgjengelig. Du har 1.4.2.'),
      findsOneWidget,
    );
    expect(find.text('Senere'), findsOneWidget);
    expect(find.text('Oppdater'), findsOneWidget);
  });

  testWidgets('an Arabic prompt reads right to left in an LTR app', (
    tester,
  ) async {
    await tester.pumpWidget(
      _promptLauncher(
        const UpdateStatus.optional('1.4.2', '1.5.0'),
        locale: const Locale('ar'),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();

    final strings = UpdatePromptStrings.forLocale(const Locale('ar'));
    for (final text in [strings.optionalTitle, strings.laterButton]) {
      expect(
        Directionality.of(tester.element(find.text(text))),
        TextDirection.rtl,
        reason: text,
      );
    }
  });

  testWidgets('prompt is in English without a locale', (tester) async {
    await tester.pumpWidget(
      _promptLauncher(const UpdateStatus.required('1.4.2', '2.0.0')),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();

    expect(find.text('Update required'), findsOneWidget);
  });

  testWidgets('the language picker changes the prompt language', (
    tester,
  ) async {
    await tester.pumpWidget(
      UpdateExampleApp(updateService: _FakeUpdateService()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownMenu<Locale>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Norsk bokmål').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Preview required update'));
    await tester.pumpAndSettle();

    expect(find.text('Oppdatering kreves'), findsOneWidget);
  });

  group('on iOS', () {
    const channel = MethodChannel('update_service_example/native_alert');
    final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

    /// Answers each native alert with the next tapped index; once [taps] runs
    /// out the alert stays open (the future never completes).
    List<Map<Object?, Object?>> answerNativeAlerts(
      WidgetTester tester,
      List<int> taps,
    ) {
      final calls = <Map<Object?, Object?>>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) {
        expect(call.method, 'show');
        calls.add(call.arguments as Map<Object?, Object?>);
        return calls.length <= taps.length
            ? Future.value(taps[calls.length - 1])
            : Completer<Object?>().future;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );
      return calls;
    }

    testWidgets('optional update uses the native alert', (tester) async {
      final calls = answerNativeAlerts(tester, [1]); // "Update"
      final fake = _FakeUpdateService();
      await tester.pumpWidget(UpdateExampleApp(updateService: fake));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Preview optional update'));
      await tester.pumpAndSettle();

      expect(calls, [
        {
          'title': 'Update available',
          'message': 'Version 1.5.0 is available. You have 1.4.2.',
          'actions': ['Later', 'Update'],
          'preferredAction': 1,
          'cancelAction': 0,
        },
      ]);
      expect(fake.openStoreCalls, 1);
      expect(find.text('Update available'), findsNothing); // no Flutter dialog
    }, variant: ios);

    testWidgets('Later closes the native alert', (tester) async {
      final calls = answerNativeAlerts(tester, [0]); // "Later"
      final fake = _FakeUpdateService();
      await tester.pumpWidget(UpdateExampleApp(updateService: fake));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Preview optional update'));
      await tester.pumpAndSettle();

      expect(calls, hasLength(1));
      expect(fake.openStoreCalls, 0);
    }, variant: ios);

    testWidgets('required native alert comes back after Update', (
      tester,
    ) async {
      final calls = answerNativeAlerts(tester, [0]); // "Update", then stays
      final fake = _FakeUpdateService();
      await tester.pumpWidget(UpdateExampleApp(updateService: fake));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Preview required update'));
      await tester.pumpAndSettle();

      expect(calls, hasLength(2));
      expect(calls.first, {
        'title': 'Update required',
        'message':
            'Version 2.0.0 is required to keep using the app. You have 1.4.2.',
        'actions': ['Update'],
        'preferredAction': 0,
      });
      expect(fake.openStoreCalls, 1);
    }, variant: ios);

    testWidgets('native alert is in the passed locale', (tester) async {
      final calls = answerNativeAlerts(tester, [0]); // "Später"
      await tester.pumpWidget(
        _promptLauncher(
          const UpdateStatus.optional('1.4.2', '1.5.0'),
          locale: const Locale('de'),
        ),
      );
      await tester.tap(find.text('show'));
      await tester.pumpAndSettle();

      expect(calls, [
        {
          'title': 'Update verfügbar',
          'message':
              'Version 1.5.0 ist verfügbar. Installierte Version: 1.4.2.',
          'actions': ['Später', 'Aktualisieren'],
          'preferredAction': 1,
          'cancelAction': 0,
        },
      ]);
    }, variant: ios);

    testWidgets('native Arabic alert asks for a right-to-left layout', (
      tester,
    ) async {
      final calls = answerNativeAlerts(tester, [0]);
      await tester.pumpWidget(
        _promptLauncher(
          const UpdateStatus.optional('1.4.2', '1.5.0'),
          locale: const Locale('ar'),
        ),
      );
      await tester.tap(find.text('show'));
      await tester.pumpAndSettle();

      expect(calls.single['rightToLeft'], isTrue);
    }, variant: ios);

    for (final failure in <Exception>[
      MissingPluginException(),
      PlatformException(code: 'no_view_controller'),
    ]) {
      testWidgets(
        'falls back to the Flutter dialog on ${failure.runtimeType}',
        (tester) async {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            (call) => throw failure,
          );
          addTearDown(
            () => tester.binding.defaultBinaryMessenger
                .setMockMethodCallHandler(channel, null),
          );
          final fake = _FakeUpdateService();
          await tester.pumpWidget(UpdateExampleApp(updateService: fake));
          await tester.pumpAndSettle();

          await tester.tap(find.text('Preview optional update'));
          await tester.pumpAndSettle();

          expect(find.text('Update available'), findsOneWidget);
          expect(find.text('Later'), findsOneWidget);
        },
        variant: ios,
      );
    }
  });
}
