## 3.0.0

**Breaking changes.** Most apps need no code changes (`checkStatus`, `openStore`, `when` and `map` keep the same API), but check these:
- **Check your remote config**: `forceUpdateVersion` values such as `2.1`, `2.1.0.1`, `2.1.0+5` or `2.1.0-rc1`, which 2.0.0 ignored (giving `optional` at most), are now enforced and can give `required`.
- `openStore()` opens the store page in the App Store app on iOS (and the Google Play website in the browser when the Google Play app isn't available) instead of a browser page inside your app, which your update dialog could hide or block.
- On iOS, the check asks the App Store of the user's country instead of the US store, so users only hear about an update once their own store has it. The country is the region of the device's locale (`en_GB` → GB); pass `UpdateService.createDefault(country: 'NO')` if you know better. An app that isn't sold in that country gets `unknown`. A country the store doesn't know (such as `UK` or `IR`) is logged once and the store's default is asked instead. Google Play gets the country too, though its page has so far shown the same version everywhere.
- `UpdateStatus` is a sealed class and its four subclasses are `final`. A `switch` that covers every status no longer needs a `default`; a leftover `default`/`_` after all four cases is now an analyzer warning (`flutter analyze` fails), so remove it. A switch statement that leaves a status out must now add `default`. Classes outside the package can't implement or extend `UpdateStatus` or its subclasses (e.g. test fakes).
- Requires Dart 3.8 / Flutter 3.32 or newer.
- The platform now comes from `defaultTargetPlatform`, which is Android in widget tests: a test that mocks package info and calls `checkStatus()` now makes a Google Play request (pass `skipUpdate: true` in tests).
- Files under `lib/src/` were reorganized. Import `package:update_service/update_service.dart`; importing `src` files was never supported.

**New**
- `UpdateService.createDefault(country:)` chooses the store country; by default it's the device's region.
- `UpdatePromptStrings`: ready-made prompt text (titles, messages, button labels) for 26 locales (24 languages, with two variants each of Portuguese and Chinese). Pass a `Locale`; `null` or an unsupported locale gives English. `textDirection` says whether the text reads right to left (Arabic).
- Supports the latest dependencies, including `package_info_plus` 10 and current `url_launcher`, `http` and `html`.
- No longer depends on `freezed_annotation`, so the package doesn't conflict with the freezed version your app uses. The `UpdateStatus` API is unchanged (`when`, `map`, `copyWith`, equality, ...).
- Web builds no longer import `dart:io`, so pub.dev counts the package as WebAssembly-compatible.

**Fixes**
- Store versions with two or four parts (e.g. `162.0`, `1.2.3.4`) and versions with a `-beta`/`+build` suffix are now compared instead of returning `unknown`.
- Store requests time out after 10 seconds instead of hanging; a timeout returns `unknown`.
- An app that isn't in the App Store returns `unknown` cleanly, and `openStore()` no longer opens an invalid App Store link.
- `openStore()` never throws, including on unsupported platforms.
- `UpdateService.createDefault()` no longer crashes on web; web and desktop return `unknown`.
- Checking again on the same `UpdateService` instance now sees a new App Store release (the lookup was cached for the instance's lifetime).
- When the Google Play page can't be parsed, debug builds now log a `FormatException` instead of a plain string. `checkStatus()` returns `unknown` in every build mode, as before.

**Docs**: API documentation, a rewritten README, an example app and screenshots.

## 2.0.0
- **Breaking**: Add `forceUpdateVersion` parameter to `checkStatus` method
  - Removed automatic force update by major version; use `forceUpdateVersion` instead

## 1.3.1
- Update readme, formatting and pubspec.yaml

## 1.3.0
- Fix minor release edge case (e.g. when installed version is 1.3.0 and published is 1.2.1)

## 1.2.1
- Prepare to publish in pub.dev

## 1.2.0
- **Breaking**: Refactor `UpdateStatus` to be a freezed generated class

## 1.1.0
- Update to dart 3.0

## 1.0.1
- Open Play Store app on Android

## 1.0.0
- Initial version.
