import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:update_service/update_service.dart';

void main() => runApp(const UpdateExampleApp());

/// Checks for an update on launch and prompts the user, and lets you preview
/// both prompts.
class UpdateExampleApp extends StatelessWidget {
  const UpdateExampleApp({super.key, this.updateService});

  /// Defaults to [UpdateService.createDefault]; override it in tests.
  final UpdateService? updateService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'update_service',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF3F51B5)),
      home: HomePage(updateService: updateService),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.updateService});

  final UpdateService? updateService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final UpdateService _updateService =
      widget.updateService ?? UpdateService.createDefault();

  UpdateStatus? _status;

  /// The language of the prompts: the device language if supported, else
  /// English. Real apps usually pass `Localizations.localeOf(context)`.
  Locale _locale = UpdatePromptStrings.forLocale(
    WidgetsBinding.instance.platformDispatcher.locale,
  ).locale;

  @override
  void initState() {
    super.initState();
    _checkForUpdate();
  }

  Future<void> _checkForUpdate() async {
    // Real apps usually pass `skipUpdate: kDebugMode`. The example always
    // checks, so you can see the real result (it isn't published, so the
    // stores report `unknown`).
    final status = await _updateService.checkStatus();
    if (!mounted) return;
    setState(() => _status = status);
    await showUpdatePrompt(
      context,
      status,
      onUpdate: _updateService.openStore,
      locale: _locale,
    );
  }

  void _preview(UpdateStatus status) {
    showUpdatePrompt(
      context,
      status,
      onUpdate: _updateService.openStore,
      locale: _locale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('update_service')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: colors.primaryContainer,
              child: Icon(
                Icons.system_update_outlined,
                size: 36,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Keep your app up to date',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'update_service compares the installed version with the one '
              'in the App Store or on Google Play.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Card.outlined(
              child: ListTile(
                leading: const Icon(Icons.storefront_outlined),
                title: Text('Store check: ${_label(_status)}'),
                subtitle: const Text('Installed version 1.4.2'),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () =>
                  _preview(const UpdateStatus.required('1.4.2', '2.0.0')),
              child: const Text('Preview required update'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () =>
                  _preview(const UpdateStatus.optional('1.4.2', '1.5.0')),
              child: const Text('Preview optional update'),
            ),
            const SizedBox(height: 24),
            DropdownMenu<Locale>(
              initialSelection: _locale,
              label: const Text('Prompt language'),
              leadingIcon: const Icon(Icons.translate),
              expandedInsets: EdgeInsets.zero,
              requestFocusOnTap: false,
              onSelected: (locale) {
                if (locale != null) setState(() => _locale = locale);
              },
              dropdownMenuEntries: [
                for (final locale in UpdatePromptStrings.supportedLocales)
                  DropdownMenuEntry(
                    value: locale,
                    label:
                        _languageNames[locale.toLanguageTag()] ??
                        locale.toLanguageTag(),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _label(UpdateStatus? status) {
    if (status == null) return 'checking…';
    return status.when(
      required: (_, _) => 'required',
      optional: (_, _) => 'optional',
      upToDate: () => 'up to date',
      unknown: () => 'unknown',
    );
  }
}

/// Native names for the picker, by language tag.
const _languageNames = {
  'en': 'English',
  'nb': 'Norsk bokmål',
  'nn': 'Norsk nynorsk',
  'da': 'Dansk',
  'sv': 'Svenska',
  'fi': 'Suomi',
  'de': 'Deutsch',
  'fr': 'Français',
  'es': 'Español',
  'it': 'Italiano',
  'pt-BR': 'Português (Brasil)',
  'pt-PT': 'Português (Portugal)',
  'nl': 'Nederlands',
  'pl': 'Polski',
  'cs': 'Čeština',
  'uk': 'Українська',
  'ru': 'Русский',
  'tr': 'Türkçe',
  'ar': 'العربية',
  'hi': 'हिन्दी',
  'id': 'Bahasa Indonesia',
  'vi': 'Tiếng Việt',
  'ja': '日本語',
  'ko': '한국어',
  'zh-Hans': '简体中文',
  'zh-Hant': '繁體中文',
};

/// Shows the update prompt for [status]: a blocking prompt for a required
/// update, a dismissible one for an optional update, and nothing otherwise.
///
/// The text comes from [UpdatePromptStrings] in [locale]; without a locale
/// (or for an unsupported one) it's English.
///
/// On iOS it shows the native alert, which iOS 26+ draws with Liquid Glass.
/// Elsewhere (or if the native alert isn't available) it shows a Flutter
/// dialog: Material on Android, Cupertino on iOS.
Future<void> showUpdatePrompt(
  BuildContext context,
  UpdateStatus status, {
  required VoidCallback onUpdate,
  Locale? locale,
}) async {
  final strings = UpdatePromptStrings.forLocale(locale);
  final prompt = status.maybeWhen<_Prompt?>(
    required: (current, latest) => (
      title: strings.requiredTitle,
      message: strings.requiredMessage(
        currentVersion: current,
        newVersion: latest,
      ),
      updateLabel: strings.updateButton,
      laterLabel: null,
      textDirection: strings.textDirection,
    ),
    optional: (current, latest) => (
      title: strings.optionalTitle,
      message: strings.optionalMessage(
        currentVersion: current,
        newVersion: latest,
      ),
      updateLabel: strings.updateButton,
      laterLabel: strings.laterButton,
      textDirection: strings.textDirection,
    ),
    orElse: () => null,
  );
  if (prompt == null) return;

  if (Theme.of(context).platform == TargetPlatform.iOS) {
    try {
      await _showNativeAlert(prompt, onUpdate);
      return;
    } on MissingPluginException {
      // No native side (e.g. this code was copied without the Swift part).
    } on PlatformException {
      // The native side couldn't show the alert.
    }
    // Either way, fall back to the Flutter dialog below.
  }
  if (!context.mounted) return;
  await _showFlutterDialog(context, prompt, onUpdate);
}

/// A prompt's text. Without a [laterLabel] the prompt can't be postponed.
/// [textDirection] is the text's own direction, which can differ from the
/// app's when the prompt language is picked separately (Arabic in an
/// English app).
typedef _Prompt = ({
  String title,
  String message,
  String updateLabel,
  String? laterLabel,
  TextDirection textDirection,
});

/// Implemented in `ios/Runner/AppDelegate.swift` with `UIAlertController`.
const _nativeAlert = MethodChannel('update_service_example/native_alert');

Future<void> _showNativeAlert(_Prompt prompt, VoidCallback onUpdate) async {
  final laterLabel = prompt.laterLabel;
  final actions = [?laterLabel, prompt.updateLabel];
  final updateIndex = actions.length - 1;
  while (true) {
    final tapped = await _nativeAlert.invokeMethod<int>('show', {
      'title': prompt.title,
      'message': prompt.message,
      'actions': actions,
      'preferredAction': updateIndex,
      if (laterLabel != null) 'cancelAction': 0,
      if (prompt.textDirection == TextDirection.rtl) 'rightToLeft': true,
    });
    if (tapped != updateIndex) return;
    onUpdate();
    // A native alert always closes when tapped. A required update can't be
    // skipped, so show it again; the user sees it when back from the store.
    if (laterLabel != null) return;
  }
}

Future<void> _showFlutterDialog(
  BuildContext context,
  _Prompt prompt,
  VoidCallback onUpdate,
) {
  final laterLabel = prompt.laterLabel;
  final canPostpone = laterLabel != null;
  return showAdaptiveDialog<void>(
    context: context,
    barrierDismissible: canPostpone,
    builder: (context) => Directionality(
      textDirection: prompt.textDirection,
      child: PopScope(
        canPop: canPostpone,
        child: AlertDialog.adaptive(
          title: Text(prompt.title),
          content: Text(prompt.message),
          actions: [
            if (laterLabel != null)
              _DialogAction(
                label: laterLabel,
                onPressed: () => Navigator.of(context).pop(),
              ),
            _DialogAction(
              label: prompt.updateLabel,
              isDefault: true,
              onPressed: () {
                // A required prompt stays open: the user can't continue until
                // they have updated.
                if (canPostpone) Navigator.of(context).pop();
                onUpdate();
              },
            ),
          ],
        ),
      ),
    ),
  );
}

class _DialogAction extends StatelessWidget {
  const _DialogAction({
    required this.label,
    required this.onPressed,
    this.isDefault = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    return switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => CupertinoDialogAction(
        onPressed: onPressed,
        isDefaultAction: isDefault,
        child: Text(label),
      ),
      _ => TextButton(onPressed: onPressed, child: Text(label)),
    };
  }
}
