import 'package:package_info_plus/package_info_plus.dart';

/// Reads the installed app's version and package name with
/// `package_info_plus`.
Future<({String version, String packageName})?>
readInstalledPackageInfo() async {
  final info = await PackageInfo.fromPlatform();
  return (version: info.version, packageName: info.packageName);
}
