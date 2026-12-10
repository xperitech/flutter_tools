/// A store or app version made of one or more numeric components.
///
/// Parsing is lenient about the shapes stores actually return:
/// `2`, `162.0`, `1.2.3` and `1.2.3.4` are all valid; a `-pre-release` or
/// `+build` suffix and surrounding whitespace are ignored. Missing components
/// count as zero, so `1.2 == 1.2.0`.
class AppVersion implements Comparable<AppVersion> {
  AppVersion._(List<int> components)
    : components = List.unmodifiable(components);

  /// Parses [version], throwing a [FormatException] if it has no numeric core.
  factory AppVersion.parse(String version) {
    final core = version.trim().split(RegExp('[-+]')).first;
    if (!_numericDotted.hasMatch(core)) {
      throw FormatException('Invalid version format', version);
    }
    return AppVersion._(core.split('.').map(int.parse).toList());
  }

  static final _numericDotted = RegExp(r'^\d+(\.\d+)*$');

  /// The numeric components, e.g. `[1, 2, 3]` for `1.2.3`. Never empty.
  final List<int> components;

  @override
  int compareTo(AppVersion other) {
    final length = components.length > other.components.length
        ? components.length
        : other.components.length;
    for (var i = 0; i < length; i++) {
      final diff = _at(i).compareTo(other._at(i));
      if (diff != 0) return diff;
    }
    return 0;
  }

  int _at(int index) => index < components.length ? components[index] : 0;

  /// Whether this version is lower than [other].
  bool operator <(AppVersion other) => compareTo(other) < 0;

  /// Whether this version is lower than or equal to [other].
  bool operator <=(AppVersion other) => compareTo(other) <= 0;

  /// Whether this version is higher than [other].
  bool operator >(AppVersion other) => compareTo(other) > 0;

  /// Whether this version is higher than or equal to [other].
  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersion && compareTo(other) == 0;

  @override
  int get hashCode {
    var end = components.length;
    while (end > 1 && components[end - 1] == 0) {
      end--;
    }
    return Object.hashAll(components.take(end));
  }

  @override
  String toString() => components.join('.');
}
