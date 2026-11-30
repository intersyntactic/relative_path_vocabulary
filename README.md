# is_relative_path_vocabulary

`RelativePath`: a path relative to wherever a driver's root is,
`/`-separated and normalised, so `a/./b/../c/` is `a/c` and `/a` is `a`. The
root itself is the empty path. A `..` with nothing before it to cancel
stays, since it leaves the root.

It carries no promise about staying inside that root: whether a path may
leave it, and whether a symlink along the way does, is enforced by the
driver that touches disk. This type only normalises the text.

On the wire it is a JSON string in that normal form: `toJson` writes it,
and `fromJson` reads it back through `RelativePath.parse`, which accepts only
a string already in normal form. `a/./b` or `/a` on the wire is a
`FormatException`, not a quiet rewrite; `RelativePath(raw)` is the way to
normalise text from anywhere else. Inside a `JsonObject.strictly` decoder,
read a path field with `r.parsed('path', RelativePath.parse, '…')` so the
refusal names its field.

It holds types and does nothing, and depends on nothing but `dart:core`.
