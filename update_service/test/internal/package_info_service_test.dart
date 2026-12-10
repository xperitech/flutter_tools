import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:update_service/src/internal/installed_package_info_stub.dart'
    as web;
import 'package:update_service/src/internal/package_info_service.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Example',
      packageName: 'com.example.app',
      version: '1.4.2',
      buildNumber: '7',
      buildSignature: '',
    );
  });

  test('reads the installed version and package name', () async {
    final service = BasePackageInfoService();

    expect(await service.getAppVersion(), '1.4.2');
    expect(await service.getPackageName(), 'com.example.app');
  });

  // Web has no store, so the web build leaves package_info_plus out: its
  // Linux code imports dart:io, which stops the package compiling to WASM.
  test('reads nothing in web builds', () async {
    expect(await web.readInstalledPackageInfo(), isNull);
  });
}
