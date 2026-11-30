# Changelog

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
