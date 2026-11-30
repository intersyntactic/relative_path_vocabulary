import 'package:is_relative_path_vocabulary/is_relative_path_vocabulary.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// What `RelativePath` computed when it was built on `package:path`: the
/// reference the hand-written one must match exactly.
({String value, String folder, String extension}) _byPackagePath(String raw) {
  final normal = p.posix.normalize(raw.startsWith('/') ? '.$raw' : raw);
  final value = normal == '.' ? '' : normal;
  final String folder;
  if (value.isEmpty) {
    folder = '';
  } else if (value.split('/').last == '..') {
    folder = p.posix.normalize('$value/..');
  } else {
    final dir = p.posix.dirname(value);
    folder = dir == '.' ? '' : dir;
  }
  return (value: value, folder: folder, extension: p.posix.extension(value));
}

const _inputs = [
  '',
  '/',
  '//',
  '.',
  './',
  '..',
  '../',
  '...',
  'a',
  'a/',
  'a//',
  '/a',
  '//a',
  '/a/./b',
  './a//b/',
  'a/..',
  'a/../..',
  'a/../../b',
  '../a',
  '../..',
  '../../a/..',
  'a/b/../c',
  'a/b/..',
  'a/b/../..',
  'a/b/../../..',
  'a/./.',
  'a/.../b',
  '.env',
  'a/.env',
  '.a.b',
  'a.tar.gz',
  'a/b.tar.gz',
  'a/.b',
  'a.',
  'a..',
  'a/b.',
  'a.b/c',
  'a.b/..',
  '/..',
  '/../a',
  '..a',
  'a..b',
  'a b/c d.txt',
  'ü/ß.txt',
];

void main() {
  group('agrees with package:path', () {
    for (final raw in _inputs) {
      test("on '$raw'", () {
        final expected = _byPackagePath(raw);
        final path = RelativePath(raw);
        expect(path.value, expected.value, reason: 'value');
        expect(path.folder.value, expected.folder, reason: 'folder');
        expect(path.extension, expected.extension, reason: 'extension');
      });
    }
  });

  group('RelativePath.folder', () {
    test('a plain file is in its directory', () {
      expect(RelativePath('a/b.txt').folder, RelativePath('a'));
    });

    test('a top-level file is in root', () {
      expect(RelativePath('a.txt').folder, RelativePath.root);
    });

    test("root's folder is root", () {
      expect(RelativePath.root.folder, RelativePath.root);
    });

    test('an escaping path one level up is one level further up again', () {
      expect(RelativePath('..').folder, RelativePath('../..'));
    });

    test('an escaping path already inside a folder walks up correctly', () {
      expect(RelativePath('../a.txt').folder, RelativePath('..'));
      expect(RelativePath('../..').folder, RelativePath('../../..'));
    });
  });

  group('RelativePath wire', () {
    test('every input in normal form round-trips', () {
      for (final raw in _inputs) {
        final path = RelativePath(raw);
        expect(path.toJson(), path.value);
        expect(RelativePath.fromJson(path.toJson()), path, reason: raw);
      }
    });

    test('parse accepts exactly the normal form', () {
      for (final raw in _inputs) {
        final normal = RelativePath(raw).value == raw;
        expect(
          RelativePath.parse(raw)?.value,
          normal ? raw : null,
          reason: raw,
        );
      }
    });

    test('fromJson refuses a path not in normal form', () {
      for (final raw in ['a/./b', '/a', 'a/', 'a//b', 'a/../b', '.']) {
        expect(() => RelativePath.fromJson(raw), throwsFormatException);
      }
    });

    test('fromJson refuses a non-string', () {
      for (final json in [1, null, <Object?>[], <String, Object?>{}]) {
        expect(() => RelativePath.fromJson(json), throwsFormatException);
      }
    });
  });

  group('text a file system cannot store as written', () {
    const unstorable = [
      'a\u0000b',
      '\u0000',
      'a/\u0000',
      'a\uD800b',
      'a\uDC00b',
      'a\uD800',
      '\uDC00\uD800',
    ];

    test('parse and fromJson refuse it', () {
      for (final raw in unstorable) {
        expect(RelativePath.parse(raw), isNull, reason: raw);
        expect(() => RelativePath.fromJson(raw), throwsFormatException);
      }
    });

    test('the constructor refuses it as an ArgumentError', () {
      for (final raw in unstorable) {
        expect(() => RelativePath(raw), throwsArgumentError);
      }
    });

    test('a paired surrogate, a character outside the BMP, is kept', () {
      const emoji = 'a/\u{1F600}.txt';
      expect(RelativePath.parse(emoji)?.value, emoji);
      expect(RelativePath(emoji).value, emoji);
    });
  });
}
