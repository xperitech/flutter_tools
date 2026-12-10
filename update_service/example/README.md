# update_service example

A small app that uses [`update_service`](https://pub.dev/packages/update_service):

- on launch it checks the store and, if an update is found, shows a prompt
  (this example isn't published, so the real check reports `unknown`);
- **Preview required update** shows the blocking prompt used when the installed
  version is below your `forceUpdateVersion`;
- **Preview optional update** shows the prompt users can postpone.

On iOS the prompt is the system alert (`UIAlertController`), so iOS 26 and newer
draw it with Liquid Glass. It's shown through a small method channel in
[`ios/Runner/AppDelegate.swift`](https://github.com/XperiTech/flutter_tools/blob/master/update_service/example/ios/Runner/AppDelegate.swift);
if you copy only the Dart code, iOS falls back to a Flutter Cupertino dialog.
Android uses a Material dialog. The text comes from `UpdatePromptStrings` in
the language picked under **Prompt language** (the device language by default,
English if it isn't supported). See `showUpdatePrompt` in
[`lib/main.dart`](lib/main.dart).

```sh
flutter run
```

Requires Flutter 3.47 or newer (it uses the `material_ui` and `cupertino_ui`
packages).
