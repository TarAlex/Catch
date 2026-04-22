import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

void main() {
  // ── Fixtures ──────────────────────────────────────────────────────────────

  final baseUrl = InboxItem(
    id: 'test-id-1',
    type: ItemType.url,
    title: 'Flutter docs',
    createdAt: DateTime(2024, 6, 15, 10, 0),
    updatedAt: DateTime(2024, 6, 15, 10, 0),
    url: 'https://docs.flutter.dev/ui/widgets',
    tags: const ['flutter', 'docs'],
  );

  final baseFile = InboxItem(
    id: 'test-id-2',
    type: ItemType.image,
    title: 'screenshot.jpg',
    createdAt: DateTime(2024, 6, 15, 11, 0),
    updatedAt: DateTime(2024, 6, 15, 11, 0),
    localFilePath: '/cache/screenshot.jpg',
    mimeType: 'image/jpeg',
    originalFileName: 'screenshot.jpg',
    fileSizeBytes: 204800,
  );

  // ── domain() getter ───────────────────────────────────────────────────────

  group('domain getter', () {
    test('extracts host from a valid URL, strips www', () {
      expect(baseUrl.domain, 'docs.flutter.dev');
    });

    test('returns empty string when url is null', () {
      final item = baseUrl.copyWith(url: null);
      expect(item.domain, '');
    });

    test('returns empty string for a malformed URL', () {
      final item = baseUrl.copyWith(url: 'not a url !!');
      expect(item.domain, '');
    });

    test('strips www prefix', () {
      final item = baseUrl.copyWith(url: 'https://www.example.com/path');
      expect(item.domain, 'example.com');
    });
  });

  // ── hasFile / hasUrl ──────────────────────────────────────────────────────

  group('hasFile', () {
    test('true when localFilePath is set', () {
      expect(baseFile.hasFile, isTrue);
    });
    test('false when localFilePath is null', () {
      expect(baseUrl.hasFile, isFalse);
    });
  });

  group('hasUrl', () {
    test('true when url is non-empty', () {
      expect(baseUrl.hasUrl, isTrue);
    });
    test('false when url is null', () {
      expect(baseFile.hasUrl, isFalse);
    });
    test('false when url is empty string', () {
      final item = baseUrl.copyWith(url: '');
      expect(item.hasUrl, isFalse);
    });
  });

  // ── copyWith immutability ─────────────────────────────────────────────────

  group('copyWith', () {
    test('returns a new instance, does not mutate original', () {
      final updated = baseUrl.copyWith(title: 'Updated title');
      expect(updated.title, 'Updated title');
      expect(baseUrl.title, 'Flutter docs'); // unchanged
    });

    test('preserves unchanged fields', () {
      final updated = baseUrl.copyWith(comment: 'good read');
      expect(updated.id, baseUrl.id);
      expect(updated.type, baseUrl.type);
      expect(updated.tags, baseUrl.tags);
    });

    test('updated item is not equal to original', () {
      final updated = baseUrl.copyWith(title: 'New title');
      expect(updated, isNot(equals(baseUrl)));
    });
  });

  // ── Equality (freezed value equality) ────────────────────────────────────

  group('equality', () {
    test('two identical items are equal', () {
      final a = InboxItem(
        id: 'abc',
        type: ItemType.note,
        title: 'Hello',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );
      final b = InboxItem(
        id: 'abc',
        type: ItemType.note,
        title: 'Hello',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );
      expect(a, equals(b));
    });

    test('items with different ids are not equal', () {
      final a = baseUrl;
      final b = baseUrl.copyWith(id: 'different-id');
      expect(a, isNot(equals(b)));
    });
  });

  // ── Default values ────────────────────────────────────────────────────────

  group('defaults', () {
    test('tags defaults to empty list', () {
      final item = InboxItem(
        id: 'x',
        type: ItemType.note,
        title: 'hi',
        createdAt: DateTime(2024),
        updatedAt: DateTime(2024),
      );
      expect(item.tags, isEmpty);
    });

    test('isVaultSynced defaults to false', () {
      expect(baseUrl.isVaultSynced, isFalse);
    });

    test('metadata defaults to empty map', () {
      expect(baseUrl.metadata, isEmpty);
    });
  });
}
