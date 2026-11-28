# is_relative_path_vocabulary

`RelativePath`: a path relative to wherever a driver's root is,
`/`-separated and normalised, so `a/./b/../c/` is `a/c` and `/a` is `a`. The
root itself is the empty path. A `..` with nothing before it to cancel
stays, since it leaves the root.

It carries no promise about staying inside that root: whether a path may
leave it, and whether a symlink along the way does, is enforced by the
driver that touches disk. This type only normalises the text.

`encodeRelativePath` / `decodeRelativePath` carry it as a JSON string. A
decode throws a `FormatException` naming the field.

It holds types and does nothing, and depends on nothing but `dart:core`.
