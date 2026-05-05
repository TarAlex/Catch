import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:catch_app/application/providers/core_providers.dart';
import 'package:catch_app/core/theme/app_theme.dart';
import 'package:catch_app/domain/entities/inbox_item.dart';
import 'package:catch_app/domain/enums/item_type.dart';
import 'package:catch_app/domain/repositories/inbox_repository.dart';

import 'package:riverpod/src/framework.dart' show Override;

// ── Fixed timestamps (deterministic tests) ────────────────────────────────────

final kTestNow = DateTime(2024, 6, 15, 14, 30, 0);
final kTestYesterday = DateTime(2024, 6, 14, 9, 0, 0);

// ── Item factories ────────────────────────────────────────────────────────────

/// Creates a minimal [InboxItem] with sensible defaults.
InboxItem makeItem({
  String id = 'test-id',
  ItemType type = ItemType.url,
  String title = 'Test item',
  String? url,
  String? content,
  String? localFilePath,
  String? mimeType,
  String? originalFileName,
  int? fileSizeBytes,
  List<String> tags = const [],
  String? comment,
  bool isVaultSynced = false,
  DateTime? createdAt,
  DateTime? updatedAt,
  Map<String, dynamic> metadata = const {},
}) {
  final ts = createdAt ?? kTestNow;
  return InboxItem(
    id: id,
    type: type,
    title: title,
    createdAt: ts,
    updatedAt: updatedAt ?? ts,
    url: url ?? (type == ItemType.url ? 'https://example.com' : null),
    content: content,
    localFilePath: localFilePath,
    mimeType: mimeType,
    originalFileName: originalFileName,
    fileSizeBytes: fileSizeBytes,
    tags: tags,
    comment: comment,
    isVaultSynced: isVaultSynced,
    metadata: metadata,
  );
}

/// A set of pre-built items covering every [ItemType].
List<InboxItem> get testItems => [
      makeItem(id: '1', type: ItemType.url, title: 'Flutter docs',
          url: 'https://flutter.dev'),
      makeItem(id: '2', type: ItemType.note, title: 'Shopping list',
          content: 'Milk, eggs, bread'),
      makeItem(id: '3', type: ItemType.image, title: 'screenshot.jpg',
          localFilePath: '/cache/screenshot.jpg',
          mimeType: 'image/jpeg', fileSizeBytes: 204800,
          originalFileName: 'screenshot.jpg'),
      makeItem(id: '4', type: ItemType.document, title: 'report.pdf',
          localFilePath: '/cache/report.pdf',
          mimeType: 'application/pdf', fileSizeBytes: 1048576),
      makeItem(id: '5', type: ItemType.audio, title: 'podcast.mp3',
          localFilePath: '/cache/podcast.mp3',
          mimeType: 'audio/mpeg', fileSizeBytes: 5242880,
          metadata: const {'duration_ms': 1800000}),
      makeItem(id: '6', type: ItemType.video, title: 'clip.mp4',
          localFilePath: '/cache/clip.mp4',
          mimeType: 'video/mp4', fileSizeBytes: 20971520),
    ];

// ── Fake repository ───────────────────────────────────────────────────────────

/// Minimal in-memory [InboxRepository] for widget and unit tests.
class FakeInboxRepository implements InboxRepository {
  FakeInboxRepository([List<InboxItem>? seed])
      : _items = List.from(seed ?? []);

  final List<InboxItem> _items;

  @override
  Future<List<InboxItem>> getAllItems() async =>
      List.unmodifiable(_items);

  @override
  Future<List<InboxItem>> getItemsByType(ItemType type) async =>
      _items.where((i) => i.type == type).toList();

  @override
  Future<List<InboxItem>> searchItems(String query) async {
    final q = query.toLowerCase();
    return _items
        .where((i) =>
            i.title.toLowerCase().contains(q) ||
            (i.url?.toLowerCase().contains(q) ?? false) ||
            (i.content?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  @override
  Future<InboxItem?> getItemById(String id) async =>
      _items.where((i) => i.id == id).firstOrNull;

  @override
  Future<void> addItem(InboxItem item) async => _items.add(item);

  @override
  Future<void> updateItem(InboxItem item) async {
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx != -1) _items[idx] = item;
  }

  @override
  Future<void> deleteItem(String id) async =>
      _items.removeWhere((i) => i.id == id);

  @override
  Future<void> clearAll() async => _items.clear();

  @override
  Stream<List<InboxItem>> watchAllItems() => const Stream.empty();
}

// ── Widget pump helpers ───────────────────────────────────────────────────────

/// Wraps [widget] in a [ProviderScope] + [MaterialApp] with the app's dark
/// theme and pumps it. Accepts optional [overrides] for provider substitution.
Future<void> pumpWidget(
  WidgetTester tester,
  Widget widget, {
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(body: widget),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Convenience: wraps [widget] with a fake [InboxRepository] seeded with
/// [items], then pumps.
Future<void> pumpWithFakeInbox(
  WidgetTester tester,
  Widget widget, {
  List<InboxItem>? items,
  List<Override> extraOverrides = const [],
}) async {
  final repo = FakeInboxRepository(items ?? testItems);
  await pumpWidget(
    tester,
    widget,
    overrides: [
      inboxRepositoryProvider.overrideWithValue(repo),
      ...extraOverrides,
    ],
  );
}
