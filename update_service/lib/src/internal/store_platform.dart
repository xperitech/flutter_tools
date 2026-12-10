import 'package:flutter/foundation.dart';

/// The app store a platform publishes to.
enum StorePlatform {
  /// Google Play.
  android,

  /// Apple App Store.
  ios,

  /// Any platform without a supported store (web, desktop, ...).
  unsupported,
}

/// Detects the store for the current platform without using `dart:io`, so it
/// is safe on every platform, including web.
///
/// [isWeb] and [targetPlatform] default to [kIsWeb] and
/// [defaultTargetPlatform] and exist for testing.
StorePlatform detectStorePlatform({
  bool isWeb = kIsWeb,
  TargetPlatform? targetPlatform,
}) {
  if (isWeb) return StorePlatform.unsupported;
  return switch (targetPlatform ?? defaultTargetPlatform) {
    TargetPlatform.android => StorePlatform.android,
    TargetPlatform.iOS => StorePlatform.ios,
    _ => StorePlatform.unsupported,
  };
}
