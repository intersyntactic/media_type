# is_media_type

`MediaType` is what a file or a request body is, such as `application/pdf` or
`text/plain; charset=utf-8`: a `type/subtype` with optional `; name=value`
parameters.

- `MediaType.parse(text)` is null for anything else, line breaks included, so
  a `MediaType` can always be sent as a `content-type` header.
- Its text is kept exactly: nothing is lowercased, trimmed or reordered. Two
  equal types are the same header byte for byte, and `text/plain` and
  `Text/Plain` are different.
- Its JSON is a string. `MediaType.fromJson` throws a `JsonFieldException`
  from `checked_json` for one that isn't a media type.
