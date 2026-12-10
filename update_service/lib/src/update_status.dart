/// @docImport 'update_service.dart';
library;

/// The result of [UpdateService.checkStatus].
///
/// One of:
/// * [UpdateRequired] – the user must update before continuing,
/// * [UpdateOptional] – a newer version exists, updating is up to the user,
/// * [UpdateUpToDate] – the installed version is the latest one,
/// * [UpdateUnknown] – the status could not be determined (offline, app not
///   found in the store, unsupported platform, ...).
///
/// The class is sealed, so a `switch` that covers the four statuses needs no
/// `default`, and the analyzer reports a missing one:
///
/// ```dart
/// switch (status) {
///   case UpdateRequired(:final newVersion):
///     showBlockingDialog(newVersion);
///   case UpdateOptional(:final newVersion):
///     showDismissibleDialog(newVersion);
///   case UpdateUpToDate() || UpdateUnknown():
///     break;
/// }
/// ```
///
/// [when] / [map] (and their `maybe` / `OrNull` variants) work too.
///
/// Statuses have value equality.
sealed class UpdateStatus {
  const UpdateStatus._();

  /// An update to [newVersion] is required; [currentVersion] is installed.
  const factory UpdateStatus.required(
    String currentVersion,
    String newVersion,
  ) = UpdateRequired;

  /// An update to [newVersion] is available but optional; [currentVersion]
  /// is installed.
  const factory UpdateStatus.optional(
    String currentVersion,
    String newVersion,
  ) = UpdateOptional;

  /// The installed version is the latest published one (or newer).
  const factory UpdateStatus.upToDate() = UpdateUpToDate;

  /// The update status could not be determined.
  const factory UpdateStatus.unknown() = UpdateUnknown;

  /// Calls the callback matching this status and returns its result.
  TResult when<TResult extends Object?>({
    required TResult Function(String currentVersion, String newVersion)
    required,
    required TResult Function(String currentVersion, String newVersion)
    optional,
    required TResult Function() upToDate,
    required TResult Function() unknown,
  }) {
    final self = this;
    return switch (self) {
      UpdateRequired() => required(self.currentVersion, self.newVersion),
      UpdateOptional() => optional(self.currentVersion, self.newVersion),
      UpdateUpToDate() => upToDate(),
      UpdateUnknown() => unknown(),
    };
  }

  /// Like [when], but returns `null` when the matching callback is omitted.
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String currentVersion, String newVersion)? required,
    TResult? Function(String currentVersion, String newVersion)? optional,
    TResult? Function()? upToDate,
    TResult? Function()? unknown,
  }) {
    final self = this;
    return switch (self) {
      UpdateRequired() => required?.call(self.currentVersion, self.newVersion),
      UpdateOptional() => optional?.call(self.currentVersion, self.newVersion),
      UpdateUpToDate() => upToDate?.call(),
      UpdateUnknown() => unknown?.call(),
    };
  }

  /// Like [when], but calls [orElse] when the matching callback is omitted.
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String currentVersion, String newVersion)? required,
    TResult Function(String currentVersion, String newVersion)? optional,
    TResult Function()? upToDate,
    TResult Function()? unknown,
    required TResult Function() orElse,
  }) {
    final self = this;
    return switch (self) {
      UpdateRequired() when required != null => required(
        self.currentVersion,
        self.newVersion,
      ),
      UpdateOptional() when optional != null => optional(
        self.currentVersion,
        self.newVersion,
      ),
      UpdateUpToDate() when upToDate != null => upToDate(),
      UpdateUnknown() when unknown != null => unknown(),
      _ => orElse(),
    };
  }

  /// Calls the callback matching this status with the typed status.
  TResult map<TResult extends Object?>({
    required TResult Function(UpdateRequired value) required,
    required TResult Function(UpdateOptional value) optional,
    required TResult Function(UpdateUpToDate value) upToDate,
    required TResult Function(UpdateUnknown value) unknown,
  }) {
    final self = this;
    return switch (self) {
      UpdateRequired() => required(self),
      UpdateOptional() => optional(self),
      UpdateUpToDate() => upToDate(self),
      UpdateUnknown() => unknown(self),
    };
  }

  /// Like [map], but returns `null` when the matching callback is omitted.
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(UpdateRequired value)? required,
    TResult? Function(UpdateOptional value)? optional,
    TResult? Function(UpdateUpToDate value)? upToDate,
    TResult? Function(UpdateUnknown value)? unknown,
  }) {
    final self = this;
    return switch (self) {
      UpdateRequired() => required?.call(self),
      UpdateOptional() => optional?.call(self),
      UpdateUpToDate() => upToDate?.call(self),
      UpdateUnknown() => unknown?.call(self),
    };
  }

  /// Like [map], but calls [orElse] when the matching callback is omitted.
  TResult maybeMap<TResult extends Object?>({
    TResult Function(UpdateRequired value)? required,
    TResult Function(UpdateOptional value)? optional,
    TResult Function(UpdateUpToDate value)? upToDate,
    TResult Function(UpdateUnknown value)? unknown,
    required TResult Function() orElse,
  }) {
    final self = this;
    return switch (self) {
      UpdateRequired() when required != null => required(self),
      UpdateOptional() when optional != null => optional(self),
      UpdateUpToDate() when upToDate != null => upToDate(self),
      UpdateUnknown() when unknown != null => unknown(self),
      _ => orElse(),
    };
  }
}

/// The user must update from [currentVersion] to [newVersion].
///
/// Returned when a `forceUpdateVersion` was given, the installed version is
/// lower than it, and the published version satisfies it.
final class UpdateRequired extends UpdateStatus {
  /// Creates a required-update status.
  const UpdateRequired(this.currentVersion, this.newVersion) : super._();

  /// The installed version.
  final String currentVersion;

  /// The version published in the store.
  final String newVersion;

  /// Returns a copy with the given fields replaced.
  UpdateRequired copyWith({String? currentVersion, String? newVersion}) =>
      UpdateRequired(
        currentVersion ?? this.currentVersion,
        newVersion ?? this.newVersion,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other.runtimeType == runtimeType &&
          other is UpdateRequired &&
          other.currentVersion == currentVersion &&
          other.newVersion == newVersion);

  @override
  int get hashCode => Object.hash(runtimeType, currentVersion, newVersion);

  @override
  String toString() =>
      'UpdateStatus.required(currentVersion: $currentVersion, '
      'newVersion: $newVersion)';
}

/// A newer version ([newVersion]) is available; updating from
/// [currentVersion] is optional.
final class UpdateOptional extends UpdateStatus {
  /// Creates an optional-update status.
  const UpdateOptional(this.currentVersion, this.newVersion) : super._();

  /// The installed version.
  final String currentVersion;

  /// The version published in the store.
  final String newVersion;

  /// Returns a copy with the given fields replaced.
  UpdateOptional copyWith({String? currentVersion, String? newVersion}) =>
      UpdateOptional(
        currentVersion ?? this.currentVersion,
        newVersion ?? this.newVersion,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other.runtimeType == runtimeType &&
          other is UpdateOptional &&
          other.currentVersion == currentVersion &&
          other.newVersion == newVersion);

  @override
  int get hashCode => Object.hash(runtimeType, currentVersion, newVersion);

  @override
  String toString() =>
      'UpdateStatus.optional(currentVersion: $currentVersion, '
      'newVersion: $newVersion)';
}

/// The installed version is the latest published one (or newer).
final class UpdateUpToDate extends UpdateStatus {
  /// Creates an up-to-date status.
  const UpdateUpToDate() : super._();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'UpdateStatus.upToDate()';
}

/// The update status could not be determined.
///
/// For example: no internet connection, the app was not found in the store,
/// the store response could not be parsed, or the platform has no supported
/// store.
final class UpdateUnknown extends UpdateStatus {
  /// Creates an unknown status.
  const UpdateUnknown() : super._();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other.runtimeType == runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'UpdateStatus.unknown()';
}
