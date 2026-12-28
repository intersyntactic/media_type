import 'dart:convert';

import 'package:checked_json/checked_json.dart';
import 'package:is_media_type/is_media_type.dart';
import 'package:test/test.dart';

void main() {
  group('parse', () {
    for (final good in [
      'application/json',
      'application/vnd.api+json',
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      'text/plain; charset=utf-8',
      'text/plain;charset="utf-8"',
      'text/plain \t;\t a=b; c=d',
      'multipart/form-data; boundary="a b"',
      r'text/plain; name="a\"b\\c"',
    ]) {
      test('takes $good, exactly', () {
        expect(MediaType.parse(good)?.value, good);
        expect('${MediaType.parse(good)}', good);
      });
    }

    for (final bad in [
      '',
      'docx',
      'text/',
      '/plain',
      'a/b/c',
      ' text/plain',
      'text/plain ',
      'text/plain\n',
      'text/pl ain',
      'text/html;',
      'text/html; x',
      'text/html; x=',
      'text/html; x=a b',
      'text/html; x="a',
      'text/html; x="a\nb"',
      'text/html; x="a\\\nb"',
      'application/jsön',
      'text/plain; name="ö"',
      'text/plain\r\nx-injected: 1',
    ]) {
      test('refuses ${jsonEncode(bad)}', () {
        expect(MediaType.parse(bad), isNull);
      });
    }
  });

  test('keeps the exact text, so types equal only byte for byte', () {
    const raw = 'Text/Plain;  Charset="UTF-8"';
    final type = MediaType.parse(raw)!;
    expect(type.value, raw);
    expect(type, MediaType.parse(raw));
    expect(type.hashCode, MediaType.parse(raw).hashCode);
    expect(type, isNot(MediaType.parse('text/plain; charset="UTF-8"')));
  });

  test('the named types parse as themselves', () {
    for (final (type, value) in [
      (MediaType.json, 'application/json'),
      (MediaType.formUrlEncoded, 'application/x-www-form-urlencoded'),
      (MediaType.textPlain, 'text/plain; charset=utf-8'),
    ]) {
      expect(type.value, value);
      expect(MediaType.parse(value), type);
    }
  });

  group('JSON', () {
    test('is a string, and round-trips', () {
      final type = MediaType.parse('Text/Plain;  Charset="UTF-8"')!;
      final text = jsonEncode(type.toJson());
      expect(text, r'"Text/Plain;  Charset=\"UTF-8\""');
      expect(MediaType.fromJson(JsonValue.decode(text)), type);
    });

    for (final bad in ['"secret type"', '3', 'null', '{}']) {
      test('refuses $bad without repeating it', () {
        expect(
          () => MediaType.fromJson(JsonValue.decode(bad)),
          throwsA(
            isA<JsonFieldException>().having(
              (e) => e.message,
              'message',
              allOf(contains('a media type'), isNot(contains('secret'))),
            ),
          ),
        );
      });
    }
  });
}
