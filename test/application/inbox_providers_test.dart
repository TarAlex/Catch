import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/application/providers/core_providers.dart';
import 'package:drop_to_knowledge/application/providers/inbox_providers.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';
import 'package:drop_to_knowledge/domain/repositories/inbox_repository.dart';

// ── Fake repository ───────────────────────────────────────────────────────────

class FakeInboxRepository implements InboxRepository {
  final List<InboxItem> _items;
  final _changeController = StreamController<List<InboxItem>>.broadcast();

  FakeInboxRepository(this._items);

  void _notify() => _changeController.add(List.unmodifiable(_items));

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
            (i.url?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  @override
  Future<InboxItem?> getItemById(String id) async =>
      _items.where((i) => i.id == id).firstOrNull;

  @override
  Future<void> addItem(InboxItem item) async {
    _items.add(item);
    _notify();
  }

  @override
  Future<void> updateItem(InboxItem item) async {
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx != -1) _items[idx] = item;
    _notify();
  }

  @override
  Future<void> deleteItem(String id) async {
    _items.removeWhere((i) => i.id == id);
    _notify();
  }

  @override
  Future<void> clearAll() async {
    _items.clear();
    _notify();
  }

  @override
  Stream<List<InboxItem>> watchAllItems() => _changeController.stream;
}

// ── Helpers ───────────────────────────────────────────────────────────────────

InboxItem _makeItem(String id, ItemType type, String title) => InboxItem(
      id: id,
      type: type,
      title: title,
      createdAt: DateTime(2024, 1, id.hashCode % 28 + 1),
      updatedAt: DateTime(2024, 1, id.hashCode % 28 + 1),
      url: type == ItemType.url ? 'https://$id.example.com' : null,
    );

ProviderContainer _container(FakeInboxRepository repo) {
  return ProviderContainer(
    overrides: [
      inboxRepositoryProvider.overrideWithValue(repo),
    ],
  );
}

// ── Tests ─────────────────────────────────────────────────────────────────────

void main() {
  final items = [
    _makeItem('flutter', ItemType.url, 'Flutter docs'),
    _makeItem('dart', ItemType.url, 'Dart language'),
    _makeItem('note1', ItemType.note, 'Shopping list'),
    _makeItem('img1', ItemType.image, 'Screenshot'),
  ];

  // ── inboxControllerProvider ───────────────────────────────────────────────

  group('InboxController', () {
    test('loads all items on build', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      final value = await container.read(inboxControllerProvider.future);
      expect(value.length, 4);
    });

    test('deleteItem removes item from state', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      await container
          .read(inboxControllerProvider.notifier)
          .deleteItem('flutter');

      final updated =
          container.read(inboxControllerProvider).valueOrNull ?? [];
      expect(updated.any((i) => i.id == 'flutter'), isFalse);
    });

    test('clearAll empties state', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      await container.read(inboxControllerProvider.notifier).clearAll();

      final updated =
          container.read(inboxControllerProvider).valueOrNull ?? [];
      expect(updated, isEmpty);
    });

    test('updateItem replaces item in state', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      final original = items.first;
      final updated = original.copyWith(comment: 'Great resource');

      await container
          .read(inboxControllerProvider.notifier)
          .updateItem(updated);

      final state = container.read(inboxControllerProvider).valueOrNull ?? [];
      final found = state.firstWhere((i) => i.id == original.id);
      expect(found.comment, 'Great resource');
    });
  });

  // ── typeFilterProvider + filteredInboxProvider ────────────────────────────

  group('filteredInboxProvider — type filter', () {
    test('null filter returns all items', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      final result = container.read(filteredInboxProvider).valueOrNull;
      expect(result?.length, 4);
    });

    test('url filter returns only URL items', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      container.read(typeFilterProvider.notifier).state = ItemType.url;

      final result = container.read(filteredInboxProvider).valueOrNull;
      expect(result?.every((i) => i.type == ItemType.url), isTrue);
      expect(result?.length, 2);
    });

    test('image filter returns only image items', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      container.read(typeFilterProvider.notifier).state = ItemType.image;

      final result = container.read(filteredInboxProvider).valueOrNull;
      expect(result?.length, 1);
      expect(result?.first.id, 'img1');
    });
  });

  // ── searchQueryProvider + filteredInboxProvider ───────────────────────────

  group('filteredInboxProvider — search', () {
    test('search by title keyword filters correctly', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      container.read(searchQueryProvider.notifier).state = 'flutter';

      final result = container.read(filteredInboxProvider).valueOrNull;
      expect(result?.length, 1);
      expect(result?.first.title, 'Flutter docs');
    });

    test('search is case-insensitive', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      container.read(searchQueryProvider.notifier).state = 'DART';

      final result = container.read(filteredInboxProvider).valueOrNull;
      expect(result?.length, 1);
    });

    test('empty query returns all items', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      container.read(searchQueryProvider.notifier).state = '';

      final result = container.read(filteredInboxProvider).valueOrNull;
      expect(result?.length, 4);
    });

    test('combined type + search filter', () async {
      final repo = FakeInboxRepository(List.from(items));
      final container = _container(repo);
      addTearDown(container.dispose);

      await container.read(inboxControllerProvider.future);
      container.read(typeFilterProvider.notifier).state = ItemType.url;
      container.read(searchQueryProvider.notifier).state = 'dart';

      final result = container.read(filteredInboxProvider).valueOrNull;
      expect(result?.length, 1);
      expect(result?.first.id, 'dart');
    });
  });
}
