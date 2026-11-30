# is_relative_path_vocabulary

`RelativePath`: a path relative to wherever a driver's root is,
`/`-separated and normalised, so `a/./b/../c/` is `a/c` and `/a` is `a`. The
root itself is the empty path. A `..` with nothing before it to cancel
stays, since it leaves the root.

It carries no promise about staying inside that root: whether a path may
leave it, and whether a symlink along the way does, is enforced by the
driver that touches disk. This type normalises the text, and refuses text
a file system cannot store as written: a NUL, which ends the name early,
or a lone surrogate, which UTF-8 encoding turns into U+FFFD. Either way the
disk would change a different file from the one the path names.

On the wire it is a JSON string in that normal form: `toJson` writes it,
and `fromJson` reads it back through `RelativePath.parse`, which accepts only
a string already in normal form that a file system can store. `a/./b`, `/a`
or `a\u0000b` on the wire is a `FormatException`, not a quiet rewrite.
`RelativePath(raw)` normalises a path written in code, and throws an
`ArgumentError` for text it cannot store; text from outside goes through
`parse`. Inside a `JsonObject.strictly` decoder,
read a path field with `r.parsed('path', RelativePath.parse, '…')` so the
refusal names its field.

It holds types and does nothing, and depends on nothing but `dart:core`.
