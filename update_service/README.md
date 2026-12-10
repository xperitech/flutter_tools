### update_service

[![build](https://github.com/XperiTech/flutter_tools/actions/workflows/test.yml/badge.svg)](https://github.com/XperiTech/flutter_tools/actions/workflows/test.yml)
[![pub package](https://img.shields.io/pub/v/update_service.svg)](https://pub.dev/packages/update_service)
[![License: MIT](https://img.shields.io/badge/license-MIT-purple.svg)](https://opensource.org/licenses/MIT)

Checks the App Store (iOS) and Google Play (Android) for a newer version of your Flutter app and tells you whether the update is **required**, **optional** or **not needed**, so you can prompt your users. Versions are compared numerically, in the spirit of [semantic versioning](https://semver.org).

<p>
  <img src="https://raw.githubusercontent.com/XperiTech/flutter_tools/master/update_service/screenshots/ios_required.webp" width="200" alt="Required update prompt on iOS">
  <img src="https://raw.githubusercontent.com/XperiTech/flutter_tools/master/update_service/screenshots/ios_optional.webp" width="200" alt="Optional update prompt on iOS">
  <img src="https://raw.githubusercontent.com/XperiTech/flutter_tools/master/update_service/screenshots/android_required.webp" width="200" alt="Required update prompt on Android">
  <img src="https://raw.githubusercontent.com/XperiTech/flutter_tools/master/update_service/screenshots/android_optional.webp" width="200" alt="Optional update prompt on Android">
</p>

_Prompts from the [example app](example): required and optional update on iOS and Android._

The package has no UI of its own: you decide how to prompt. The [example app](example) shows one way: the system alert on iOS (Liquid Glass on iOS 26+) and a Material dialog on Android.

## Installation

```sh
flutter pub add update_service
```

## Quick start

```dart
import 'package:flutter/foundation.dart';
import 'package:update_service/update_service.dart';

final updateService = UpdateService.createDefault();

Future<void> checkForUpdate() async {
  final status = await updateService.checkStatus(
    // Don't hit the stores while developing.
    skipUpdate: kDebugMode,
    // Optional: versions below this one must update (see "Force updates").
    forceUpdateVersion: '2.1.0',
  );

  status.when(
    required: (currentVersion, newVersion) {
      // Block the app and ask the user to update, then:
      updateService.openStore();
    },
    optional: (currentVersion, newVersion) {
      // Suggest the update; let the user postpone it.
    },
    upToDate: () {},
    unknown: () {
      // Offline, app not in the store, unsupported platform, ...
      // Let the user carry on.
    },
  );
}
```

`checkStatus` never throws: anything that goes wrong becomes `UpdateStatus.unknown()`.

### Pattern matching

`UpdateStatus` is a sealed class, so a `switch` covering its four cases needs no `default`, and the analyzer tells you when one is missing:

```dart
switch (status) {
  case UpdateRequired(:final newVersion):
    showRequiredUpdateDialog(newVersion);
  case UpdateOptional(:final newVersion):
    showOptionalUpdateDialog(newVersion);
  case UpdateUpToDate() || UpdateUnknown():
    break;
}
```

## How the status is decided

| Status | When |
| --- | --- |
| `required(current, new)` | `forceUpdateVersion` is set, the installed version is lower than it, **and** the store already has a version that satisfies it. |
| `optional(current, new)` | The store version is higher than the installed one (and the update isn't required). |
| `upToDate()` | The installed version is the same as or higher than the store version, or `skipUpdate` is `true`. |
| `unknown()` | The status couldn't be determined: no connection, a store request taking longer than 10 seconds, the app not found in the store, an unreadable store version, or an unsupported platform. |

Versions may have one or more numeric parts (`2`, `1.4`, `1.4.2`, `1.4.2.1`); missing parts count as zero and a `-beta`/`+45` suffix is ignored. A version that isn't numeric (for example Google Play's "Varies with device") results in `unknown()`.

## Force updates

Pass the lowest version your backend still supports as `forceUpdateVersion`. Keeping it outside the app, for example in Firebase Remote Config, lets you raise it without shipping a release:

```dart
final minimumVersion = remoteConfig.getString('minimum_app_version'); // e.g. "2.1.0"
final status = await updateService.checkStatus(
  forceUpdateVersion: minimumVersion.isEmpty ? null : minimumVersion,
);
```

Users are only told an update is required once the store actually has a version that satisfies `forceUpdateVersion`, so a release that is still rolling out never traps them in a loop. An invalid `forceUpdateVersion` is ignored (and logged).

## Translated prompt text

`UpdatePromptStrings` has ready-made text for your prompts (titles, messages and button labels) for 26 locales, so you don't have to write and translate it yourself. Pass your app's locale; when it is `null` or not supported, you get English:

```dart
final strings = UpdatePromptStrings.forLocale(Localizations.localeOf(context));

final status = await updateService.checkStatus();
status.whenOrNull(
  optional: (currentVersion, newVersion) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(strings.optionalTitle), // "Update available"
      content: Text(strings.optionalMessage(
        currentVersion: currentVersion,
        newVersion: newVersion,
      )), // "Version 1.5.0 is available. You have 1.4.2."
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.laterButton), // "Later"
        ),
        TextButton(
          onPressed: updateService.openStore,
          child: Text(strings.updateButton), // "Update"
        ),
      ],
    ),
  ),
);
```

Supported: English, Norwegian (Bokmål and Nynorsk), Danish, Swedish, Finnish, German, French, Spanish, Italian, Portuguese (Brazil and Portugal), Dutch, Polish, Czech, Ukrainian, Russian, Turkish, Arabic, Hindi, Indonesian, Vietnamese, Japanese, Korean and Chinese (Simplified and Traditional). The language decides, so `de_AT` gets German; `UpdatePromptStrings.supportedLocales` lists them all.

If the prompt's language can differ from your app's (for example a language picker), wrap the dialog in `Directionality(textDirection: strings.textDirection, child: ...)` so Arabic reads right to left.

Spotted a translation that could be better? Please [open an issue](https://github.com/XperiTech/flutter_tools/issues).

## Platform notes

- **Store country.** After a release, the App Store updates country by country (this can take up to a day). So on iOS the service asks the App Store of the user's country and only reports an update once that store has it. If the app isn't sold there, the result is `unknown()`.
  - By default the country is the region of the device's locale, read at every check: `en_GB` gives GB. On Android that's the region of the user's language setting, which can differ from where they live. If you know the user's store country (for example from their account), pass it: `UpdateService.createDefault(country: 'NO')`.
  - A device locale without a region asks the store's default, which is the US for the App Store. A country the store doesn't know (such as `UK` or `IR`) is logged once and the default is asked instead.
  - Google Play gets the country too, but its page has so far shown the same version in every country.
- **iOS** uses Apple's public iTunes lookup API with your bundle id.
- **Android** reads the version from your app's Google Play page. Google can change that page at any time. If it does, `checkStatus()` returns `unknown()`, and debug builds also log the parsing error.
- **Web and desktop** always get `unknown()`, and `openStore()` does nothing.

`openStore()` opens the Google Play app (falling back to the Google Play website in the browser) or the page in the App Store app. The page never opens inside your app, so your update dialog can stay on screen. It never throws.

## Example

See [`example/lib/main.dart`](example/lib/main.dart) for a complete app with a blocking dialog for required updates and a dismissible one for optional updates.

## Migrating to 3.0

Most apps upgrade without code changes: `checkStatus`, `openStore` and `UpdateStatus` (`when`, `map`, `copyWith`, ...) keep the same API. Before you ship, check:

- **`forceUpdateVersion` in your remote config.** Values with two or four parts or a suffix (`2.1`, `2.1.0.1`, `2.1.0+5`, `2.1.0-rc1`) were ignored by 2.x and are now enforced, so they can make an update required.
- **Flutter 3.32 / Dart 3.8** or newer is required.
- **Tests:** widget tests run as Android, so pass `skipUpdate: true` to keep `checkStatus()` from making a Google Play request.
- **`switch` on `UpdateStatus`.** It is now sealed: a switch statement must cover every status or have a `default`, and a `default`/`_` after all four cases is now an analyzer warning, so remove it. Classes outside the package can no longer implement `UpdateStatus` or its subclasses (for example test fakes; use the real statuses instead, such as `UpdateStatus.optional('1.0.0', '1.1.0')`).
- **Store country.** On iOS the check now asks the App Store of the device locale's region instead of the US store, so users hear about an update once their own store has it. Pass `country:` to `createDefault` to choose it yourself.

See the [changelog](CHANGELOG.md) for everything else.

## Migrating to 2.x

2.0.0 removed the automatic "major version bump means required update" rule. An update is now required only when you pass `forceUpdateVersion`:

```dart
final status = await updateService.checkStatus(
  skipUpdate: kDebugMode,
  forceUpdateVersion: '2.1.0', // installed versions below 2.1.0 must update
);
```
