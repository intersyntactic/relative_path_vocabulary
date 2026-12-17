# Changelog

## 0.2.2

- `parse` and `fromJson` refuse a path with a noncharacter (U+FDD0 to
  U+FDEF, and the last two code points of each plane, such as U+FFFE), and
  `RelativePath(raw)` refuses it with an `ArgumentError`. A `JsonObject`
  already refuses such text, so the path could be built but not recorded. A
  file whose name holds a noncharacter can no longer be named by a
  `RelativePath`.
- Depends on `checked_json`, whose `isInterchangeText` is the rule for
  noncharacters and lone surrogates. It needs 0.7.5 or later: beside an
  older `checked_json`, pub keeps 0.2.1 without an error.

## 0.2.1

- `parse` and `fromJson` refuse a path a file system cannot store as
  written: one with a NUL, which ends the name early, so `a\u0000b` acted
  on `a`; or one with a lone surrogate, which UTF-8 encoding turns into
  U+FFFD. `RelativePath(raw)` refuses the same text with an
  `ArgumentError`. A character outside the BMP, written as a surrogate
  pair, is still a path.

## 0.2.0

- Breaking: `encodeRelativePath` / `decodeRelativePath` are gone.
  `RelativePath` carries its own JSON: `toJson` writes its normal form as a
  string, and `RelativePath.fromJson` reads one back through the new
  `RelativePath.parse`.
- Breaking for the wire: `parse` and `fromJson` accept only a path already
  in normal form, the form `toJson` writes. `a/./b`, `/a`, `a/` and the like
  are refused with a `FormatException` instead of being normalised on the
  way in. `RelativePath(raw)` still normalises text from anywhere else.

## 0.1.0

- `RelativePath`, with `encodeRelativePath` / `decodeRelativePath`, moved
  from `is_effects` 0.20.0, JSON unchanged. Its normalising, `folder` and
  `extension` are now written by hand rather than with `package:path`, so a
  vocabulary depends on nothing; a test checks they agree with
  `package:path` exactly.
