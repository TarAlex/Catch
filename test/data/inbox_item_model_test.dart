import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/data/models/inbox_item_model.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

void main() {
  final now = DateTime(2024, 6, 15, 10, 30, 0);

  // ── Fixtures ──────────────────────────────────────────────────────────────

  final fullModel = InboxItemModel(
    id: 'abc-123',
    type: ItemType.url,
    title: 'Flutter docs',
    createdAt: now,
    updatedAt: now,
    url: 'https://docs.flutter.dev',
    mimeType: null,
    originalFileName: null,
    fileSizeBytes: null,
    tags: const ['flutter', 'docs'],
    comment: 'Must read',
    isVaultSynced: false,
    metadata: const {'source': 'chrome'},
  );

  final imageModel = InboxItemModel(
    id: 'img-456',
    type: ItemType.image,
    title: 'photo.jpg',
    createdAt: now,
    updatedAt: now,
    localFilePath: '/cache/photo.jpg',
    mimeType: 'image/jpeg',
    originalFileName: 'photo.jpg',
    fileSizeBytes: 512000,
    isVaultSynced: true,
  );

  // ── toMap / fromMap roundtrip ─────────────────────────────────────────────

  group('SQLite roundtrip (toMap → fromMap)', () {
    test('url model survives roundtrip', () {
      final map = fullModel.toMap();
      final restored = InboxItemModel.fromMap(map);

      expect(restored.id, fullModel.id);
      expect(restored.type, fullModel.type);
      expect(restored.title, fullModel.title);
      expect(restored.createdAt, fullModel.createdAt);
      expect(restored.updatedAt, fullModel.updatedAt);
      expect(restored.url, fullModel.url);
      expect(restored.tags, fullModel.tags);
      expect(restored.comment, fullModel.comment);
      expect(restored.isVaultSynced, fullModel.isVaultSynced);
      expect(restored.metadata, fullModel.metadata);
    });

    test('image model survives roundtrip', () {
      final map = imageModel.toMap();
      final restored = InboxItemModel.fromMap(map);

      expect(restored.id, imageModel.id);
      expect(restored.localFilePath, imageModel.localFilePath);
      expect(restored.mimeType, imageModel.mimeType);
      expect(restored.fileSizeBytes, imageModel.fileSizeBytes);
      expect(restored.isVaultSynced, isTrue);
    });

    test('toMap encodes isVaultSynced as 0/1 integer', () {
      final notSynced = fullModel.toMap();
      final synced = imageModel.toMap();
      expect(notSynced['is_vault_synced'], 0);
      expect(synced['is_vault_synced'], 1);
    });

    test('toMap serialises tags to JSON string', () {
      final map = fullModel.toMap();
      expect(map['tags'], isA<String>());
      expect(map['tags'], contains('flutter'));
    });

    test('toMap serialises empty tags as "[]"', () {
      final model = InboxItemModel(
        id: 'x',
        type: ItemType.note,
        title: 'hi',
        createdAt: now,
        updatedAt: now,
      );
      expect(model.toMap()['tags'], '[]');
    });

    test('fromMap with missing optional fields does not throw', () {
      final minimalMap = {
        'id': 'min-1',
        'type': 'note',
        'title': 'Minimal',
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
        'tags': '[]',
        'metadata': '{}',
        'is_vault_synced': 0,
      };
      expect(() => InboxItemModel.fromMap(minimalMap), returnsNormally);
    });
  });

  // ── Entity conversion ─────────────────────────────────────────────────────

  group('toEntity / fromEntity roundtrip', () {
    test('url model converts to entity and back without data loss', () {
      final entity = fullModel.toEntity();
      final restored = InboxItemModel.fromEntity(entity);

      expect(restored.id, fullModel.id);
      expect(restored.type, fullModel.type);
      expect(restored.tags, fullModel.tags);
      expect(restored.metadata, fullModel.metadata);
    });

    test('entity derived getters work after conversion', () {
      final entity = fullModel.toEntity();
      expect(entity.domain, 'docs.flutter.dev');
      expect(entity.hasUrl, isTrue);
      expect(entity.hasFile, isFalse);
    });

    test('isVaultSynced survives model→entity→model', () {
      final entity = imageModel.toEntity();
      expect(entity.isVaultSynced, isTrue);

      final back = InboxItemModel.fromEntity(entity);
      expect(back.isVaultSynced, isTrue);
    });
  });

  // ── fromEntity preserves defaults ─────────────────────────────────────────

  group('fromEntity defaults', () {
    test('entity with default tags produces model with empty list', () {
      final entity = InboxItem(
        id: 'def',
        type: ItemType.note,
        title: 'Default',
        createdAt: now,
        updatedAt: now,
      );
      final model = InboxItemModel.fromEntity(entity);
      expect(model.tags, isEmpty);
      expect(model.isVaultSynced, isFalse);
      expect(model.metadata, isEmpty);
    });
  });
}
