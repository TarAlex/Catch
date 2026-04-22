import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

void main() {
  // ── fromMime ──────────────────────────────────────────────────────────────

  group('ItemType.fromMime', () {
    test('image/* → image', () {
      expect(ItemType.fromMime('image/jpeg'), ItemType.image);
      expect(ItemType.fromMime('image/png'), ItemType.image);
      expect(ItemType.fromMime('image/webp'), ItemType.image);
    });

    test('audio/* → audio', () {
      expect(ItemType.fromMime('audio/mpeg'), ItemType.audio);
      expect(ItemType.fromMime('audio/aac'), ItemType.audio);
    });

    test('video/* → video', () {
      expect(ItemType.fromMime('video/mp4'), ItemType.video);
      expect(ItemType.fromMime('video/webm'), ItemType.video);
    });

    test('application/pdf → document', () {
      expect(ItemType.fromMime('application/pdf'), ItemType.document);
    });

    test('office MIME types → document', () {
      expect(
        ItemType.fromMime('application/vnd.openxmlformats-officedocument'
            '.wordprocessingml.document'),
        ItemType.document,
      );
      expect(
        ItemType.fromMime('application/vnd.ms-excel'),
        ItemType.document,
      );
    });

    test('text/* → note', () {
      expect(ItemType.fromMime('text/plain'), ItemType.note);
      expect(ItemType.fromMime('text/html'), ItemType.note);
    });

    test('null → unknown', () {
      expect(ItemType.fromMime(null), ItemType.unknown);
    });

    test('unrecognised MIME → unknown', () {
      expect(ItemType.fromMime('application/octet-stream'), ItemType.unknown);
    });
  });

  // ── value / fromValue roundtrip ───────────────────────────────────────────

  group('serialisation roundtrip', () {
    for (final type in ItemType.values) {
      test('$type roundtrips through value/fromValue', () {
        final serialised = type.value;
        final deserialised = ItemType.fromValue(serialised);
        expect(deserialised, type);
      });
    }

    test('unknown string → unknown', () {
      expect(ItemType.fromValue('not_a_real_type'), ItemType.unknown);
    });
  });

  // ── vaultDirectory ───────────────────────────────────────────────────────

  group('vaultDirectory', () {
    test('url → links', () => expect(ItemType.url.vaultDirectory, 'links'));
    test('note → notes', () => expect(ItemType.note.vaultDirectory, 'notes'));
    test('image → images', () => expect(ItemType.image.vaultDirectory, 'images'));
    test('document → documents', () =>
        expect(ItemType.document.vaultDirectory, 'documents'));
    test('audio → audio', () => expect(ItemType.audio.vaultDirectory, 'audio'));
    test('video → video', () => expect(ItemType.video.vaultDirectory, 'video'));
    test('unknown → misc', () =>
        expect(ItemType.unknown.vaultDirectory, 'misc'));
  });

  // ── label ─────────────────────────────────────────────────────────────────

  group('label', () {
    test('each type has a non-empty label', () {
      for (final type in ItemType.values) {
        expect(type.label, isNotEmpty,
            reason: '$type should have a label');
      }
    });
  });
}
