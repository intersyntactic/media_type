/// A checked media type, kept as the exact text it was read from.
library;

import 'package:checked_json/checked_json.dart';

/// What a file or a request body is, such as `application/pdf`: a
/// `type/subtype` with optional `; name=value` parameters, in visible ASCII
/// with spaces and tabs only around a `;` or inside a quoted value, so
/// dart:io can always send it as a `content-type`.
///
/// [value] is exactly the text parsed: nothing is lowercased, trimmed or
/// reordered. So two equal types are the same header byte for byte.
final class MediaType {
  const MediaType._(this.value);

  static const json = MediaType._('application/json');
  static const formUrlEncoded = MediaType._(
    'application/x-www-form-urlencoded',
  );
  static const textPlain = MediaType._('text/plain; charset=utf-8');

  /// [raw] as a media type, or null unless it is `type/subtype` made of
  /// HTTP tokens, each parameter a token `=` a token or a quoted string,
  /// with no leading or trailing whitespace.
  static MediaType? parse(String raw) =>
      _mediaType.hasMatch(raw) ? MediaType._(raw) : null;

  static const _token = r"[!#$%&'*+\-.^_`|~0-9A-Za-z]+";
  static const _quoted = r'"(?:[\t \x21\x23-\x5b\x5d-\x7e]|\\[\t\x20-\x7e])*"';
  static final _mediaType = RegExp(
    '^$_token/$_token(?:[ \t]*;[ \t]*$_token=(?:$_token|$_quoted))*\$',
  );

  final String value;

  /// The media type as a JSON string.
  String toJson() => value;

  /// [json] as a media type, or a [JsonFieldException] at its path when it
  /// is not a string or [parse] refuses it.
  factory MediaType.fromJson(JsonValue json) =>
      json.asParsed(parse, const WantedPhrase('a media type'));

  @override
  bool operator ==(Object other) => other is MediaType && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}
