import 'relative_path.dart';

/// [json] as a [String], or a [FormatException] naming [field].
String _string(Object? json, String field) => switch (json) {
  final String s => s,
  _ => throw FormatException('$field: not a string'),
};

// RelativePath

Object? encodeRelativePath(RelativePath path) => path.value;

RelativePath decodeRelativePath(Object? json, [String field = 'path']) =>
    RelativePath(_string(json, field));
