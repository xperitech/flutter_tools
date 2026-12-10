import 'package:update_service/src/internal/installed_package_info_stub.dart'
    if (dart.library.io) 'package:update_service/src/internal/installed_package_info.dart';

/// Reads the installed app's version and package name.
abstract class PackageInfoService {
  /// The installed version, e.g. `1.4.2`.
  Future<String?> getAppVersion();

  /// The package name (Android) or bundle id (iOS).
  Future<String?> getPackageName();
}

/// [PackageInfoService] backed by `package_info_plus`. In web builds it
/// returns `null`.
class BasePackageInfoService implements PackageInfoService {
  @override
  Future<String?> getAppVersion() async =>
      (await readInstalledPackageInfo())?.version;

  @override
  Future<String?> getPackageName() async =>
      (await readInstalledPackageInfo())?.packageName;
}
