import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/core/extensions/string_extensions.dart';

void main() {
  // ── isUrl ─────────────────────────────────────────────────────────────────
  group('isUrl', () {
    test('https URL → true', () => expect('https://example.com'.isUrl, isTrue));
    test('http URL → true', () => expect('http://example.com'.isUrl, isTrue));
    test('URL with path → true',
        () => expect('https://docs.flutter.dev/ui'.isUrl, isTrue));
    test('plain text → false',
        () => expect('just some text'.isUrl, isFalse));
    test('empty string → false', () => expect(''.isUrl, isFalse));
    test('ftp scheme → false',
        () => expect('ftp://example.com'.isUrl, isFalse));
  });

  // ── urlDomain ─────────────────────────────────────────────────────────────
  group('urlDomain', () {
    test('strips www prefix',
        () => expect('https://www.example.com'.urlDomain, 'example.com'));
    test('returns host without www',
        () => expect('https://docs.flutter.dev'.urlDomain, 'docs.flutter.dev'));
    test('non-URL → empty string',
        () => expect('not a url'.urlDomain, ''));
  });

  // ── truncate ──────────────────────────────────────────────────────────────
  group('truncate', () {
    test('short string unchanged',
        () => expect('Hello'.truncate(10), 'Hello'));
    test('exactly maxLength unchanged',
        () => expect('Hello'.truncate(5), 'Hello'));
    test('long string truncated with ellipsis',
        () => expect('Hello world'.truncate(8), 'Hello w…'));
    test('custom ellipsis',
        () => expect('Hello world'.truncate(7, ellipsis: '...'), 'Hell...'));
  });

  // ── firstLine ─────────────────────────────────────────────────────────────
  group('firstLine', () {
    test('returns first non-empty line',
        () => expect('Line 1\nLine 2\nLine 3'.firstLine, 'Line 1'));
    test('skips blank leading lines',
        () => expect('\n\nLine 1'.firstLine, 'Line 1'));
    test('single line unchanged',
        () => expect('Hello'.firstLine, 'Hello'));
  });

  // ── slug ──────────────────────────────────────────────────────────────────
  group('slug', () {
    test('basic conversion',
        () => expect('Hello World'.slug, 'hello-world'));
    test('special characters stripped',
        () => expect('Hello, World!'.slug, 'hello-world'));
    test('multiple spaces → single hyphen',
        () => expect('Hello   World'.slug, 'hello-world'));
    test('already a slug',
        () => expect('flutter-dart'.slug, 'flutter-dart'));
  });

  // ── isBlank / nullIfBlank ─────────────────────────────────────────────────
  group('isBlank', () {
    test('empty string → true', () => expect(''.isBlank, isTrue));
    test('whitespace → true', () => expect('   '.isBlank, isTrue));
    test('non-empty → false', () => expect('hi'.isBlank, isFalse));
  });

  group('nullIfBlank', () {
    test('blank → null', () => expect('  '.nullIfBlank, isNull));
    test('non-blank → self', () => expect('hi'.nullIfBlank, 'hi'));
  });

  // ── capitalised ───────────────────────────────────────────────────────────
  group('capitalised', () {
    test('lowercased first letter capitalised',
        () => expect('hello'.capitalised, 'Hello'));
    test('already capitalised unchanged',
        () => expect('Hello'.capitalised, 'Hello'));
    test('empty string unchanged', () => expect(''.capitalised, ''));
  });

  // ── file helpers ──────────────────────────────────────────────────────────
  group('fileExtension', () {
    test('.jpg', () => expect('photo.jpg'.fileExtension, '.jpg'));
    test('.PDF lowercased', () => expect('doc.PDF'.fileExtension, '.pdf'));
    test('no extension', () => expect('README'.fileExtension, ''));
  });

  group('fileName', () {
    test('extracts basename',
        () => expect('/cache/photo.jpg'.fileName, 'photo.jpg'));
    test('no directory',
        () => expect('photo.jpg'.fileName, 'photo.jpg'));
  });

  group('fileNameWithoutExtension', () {
    test('strips extension',
        () => expect('photo.jpg'.fileNameWithoutExtension, 'photo'));
    test('no extension unchanged',
        () => expect('README'.fileNameWithoutExtension, 'README'));
    test('full path',
        () => expect('/cache/dir/clip.mp4'.fileNameWithoutExtension, 'clip'));
  });

  // ── NullableStringExtensions ──────────────────────────────────────────────
  group('NullableStringExtensions', () {
    test('null.orEmpty → ""', () => expect((null as String?).orEmpty, ''));
    test('value.orEmpty → value',
        () => expect(('hi' as String?).orEmpty, 'hi'));
    test('null.isNullOrBlank → true',
        () => expect((null as String?).isNullOrBlank, isTrue));
    test('"  ".isNullOrBlank → true',
        () => expect(('  ' as String?).isNullOrBlank, isTrue));
    test('"hi".isNullOrBlank → false',
        () => expect(('hi' as String?).isNullOrBlank, isFalse));
  });
}
