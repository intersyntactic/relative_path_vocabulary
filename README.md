# is_relative_path_vocabulary

`RelativePath`: a path relative to wherever a driver's root is,
`/`-separated and normalised, so `a/./b/../c/` is `a/c` and `/a` is `a`. The
root itself is the empty path. A `..` with nothing before it to cancel
stays, since it leaves the root.

It carries no promise about staying inside that root: whether a path may
leave it, and whether a symlink along the way does, is enforced by the
driver that touches disk. This type normalises the text, and refuses two
kinds of text:

- Text a file system cannot store as written: a NUL, which ends the name
  early, or a lone surrogate, which UTF-8 encoding turns into U+FFFD. Either
  way the disk would change a different file from the one the path names.
- Text a `JsonObject` refuses: a lone surrogate again, or a noncharacter
  (U+FDD0 to U+FDEF, and the last two code points of each plane, such as
  U+FFFE and U+FFFF). A path holding one could not be recorded. A file
  system can store such a name, so a file that has one cannot be named by a
  `RelativePath`.

On the wire it is a JSON string in that normal form: `toJson` writes it,
and `fromJson` reads it back through `RelativePath.parse`, which accepts only
a string already in normal form with none of that text. `a/./b`, `/a` or
`a\u0000b` on the wire is a `FormatException`, not a quiet rewrite.
`RelativePath(raw)` normalises a path written in code, and throws an
`ArgumentError` for text it refuses; text from outside goes through
`parse`. Inside a `JsonObject.strictly` decoder,
read a path field with `r.parsed('path', RelativePath.parse, '…')` so the
refusal names its field.

It holds types and does nothing. It depends on `checked_json` alone, for
`isInterchangeText`, the rule for what text JSON may hold.
