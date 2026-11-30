/// A path relative to wherever a driver's root is, `/`-separated and
/// normalised. The root itself is the empty path.
///
/// Carries no promise about staying inside that root: whether a path may
/// leave it, and whether a symlink along the way does, are the operator's
/// choice, enforced by the driver that touches disk. This type normalises
/// the text, and refuses text a file system cannot store as written: a NUL,
/// which ends the name early, or a lone surrogate, which UTF-8 cannot carry.
final class RelativePath {
  /// [raw], written in code, normalised; text a file system cannot store as
  /// written is an [ArgumentError]. Text from outside goes through [parse].
  factory RelativePath(String raw) => _storable(raw)
      ? RelativePath._(_normalise(raw))
      : throw ArgumentError.value(raw, 'raw', 'has a NUL or a lone surrogate');

  const RelativePath._(this.value);

  static const root = RelativePath._('');

  final String value;

  /// [raw] as a path when it is already in the normal form [value] keeps,
  /// so it reads back exactly as written; null for anything else, such as
  /// `a/./b` or `/a`, which a reader refuses rather than quietly rewrites,
  /// and for text a file system cannot store as written.
  static RelativePath? parse(String raw) =>
      _storable(raw) && _normalise(raw) == raw ? RelativePath._(raw) : null;

  /// Whether [raw] names on disk exactly what it says: no NUL, which a file
  /// system takes as the end of the name, and no lone surrogate, which
  /// UTF-8 encoding replaces with U+FFFD.
  static bool _storable(String raw) {
    for (var i = 0; i < raw.length; i++) {
      final unit = raw.codeUnitAt(i);
      if (unit == 0) return false;
      if (_isLowSurrogate(unit)) return false;
      if (_isHighSurrogate(unit)) {
        if (i + 1 == raw.length || !_isLowSurrogate(raw.codeUnitAt(i + 1))) {
          return false;
        }
        i++;
      }
    }
    return true;
  }

  static bool _isHighSurrogate(int unit) => unit >= 0xD800 && unit <= 0xDBFF;

  static bool _isLowSurrogate(int unit) => unit >= 0xDC00 && unit <= 0xDFFF;

  /// [json] as a path: a string [parse] accepts, or a [FormatException].
  factory RelativePath.fromJson(Object? json) => switch (json) {
    final String s =>
      parse(s) ??
          (throw const FormatException(
            'not a normalised relative path a file system can store',
          )),
    _ => throw const FormatException('not a string'),
  };

  /// The path as a JSON string, its normal form.
  String toJson() => value;

  /// [raw] with empty and `.` segments dropped and each `..` cancelling the
  /// name before it, so `a/./b/../c/` is `a/c`. A leading `/` is dropped, so
  /// `/a` is `a`. A `..` with no name before it to cancel stays, since it
  /// leaves the root.
  static String _normalise(String raw) {
    final segments = <String>[];
    for (final segment in raw.split('/')) {
      // wire-ok: path syntax, "this folder" and "go up a level"
      switch (segment) {
        case '' || '.':
          continue;
        // wire-ok: path syntax, "go up a level"
        case '..' when segments.isNotEmpty && segments.last != '..':
          segments.removeLast();
        default:
          segments.add(segment);
      }
    }
    return segments.join('/');
  }

  /// The folder this path is in; the root's folder is the root.
  ///
  /// Popping the last segment is right for a real name but wrong for a
  /// trailing `..`: a `..` does not name something to discard, it means
  /// "go up", so the folder that contains it is one level further up again,
  /// not one level back down the chain.
  RelativePath get folder {
    if (value.isEmpty) return root;
    final slash = value.lastIndexOf('/');
    final last = value.substring(slash + 1);
    // wire-ok: path syntax, "go up a level"
    if (last == '..') return RelativePath._('$value/..');
    return slash == -1 ? root : RelativePath._(value.substring(0, slash));
  }

  /// The last segment's extension, from its last `.`, such as `.gz` for
  /// `a.tar.gz`; empty when it has none, and for a name that only starts
  /// with a `.`, such as `.env`, and for `..`.
  String get extension {
    final name = value.substring(value.lastIndexOf('/') + 1);
    // wire-ok: path syntax, "go up a level", which has no extension
    if (name == '..') return '';
    final dot = name.lastIndexOf('.');
    return dot <= 0 ? '' : name.substring(dot);
  }

  @override
  bool operator ==(Object other) =>
      other is RelativePath && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
