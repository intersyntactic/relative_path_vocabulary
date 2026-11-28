# Changelog

## 0.1.0

- `RelativePath`, with `encodeRelativePath` / `decodeRelativePath`, moved
  from `is_effects` 0.20.0, JSON unchanged. Its normalising, `folder` and
  `extension` are now written by hand rather than with `package:path`, so a
  vocabulary depends on nothing; a test checks they agree with
  `package:path` exactly.
