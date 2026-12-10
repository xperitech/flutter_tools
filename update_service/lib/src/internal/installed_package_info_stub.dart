/// Web builds use this instead of `installed_package_info.dart`.
///
/// Web has no store to compare with, so there is nothing to read, and leaving
/// `package_info_plus` out keeps `dart:io` (used by its Linux code) out of web
/// builds, which lets the package compile to WebAssembly.
Future<({String version, String packageName})?>
readInstalledPackageInfo() async => null;
