import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:catch_app/application/providers/core_providers.dart';
import 'package:catch_app/domain/entities/inbox_item.dart';
import 'package:catch_app/domain/enums/item_type.dart';
import 'package:catch_app/domain/repositories/inbox_repository.dart';

// ── Controller ────────────────────────────────────────────────────────────────

/// Manages the master list of inbox items and exposes mutating actions.
///
/// The UI never calls the repository directly — it goes through this notifier.
class InboxController extends AsyncNotifier<List<InboxItem>> {
  late InboxRepository _repo;

  @override
  Future<List<InboxItem>> build() async {
    _repo = ref.watch(inboxRepositoryProvider);
    // Reload whenever the underlying datasource signals a change.
    ref.listen(
      inboxStreamProvider,
      (_, next) {
        if (next.hasValue) state = AsyncData(next.value!);
      },
    );
    return _repo.getAllItems();
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> deleteItem(String id) async {
    await _repo.deleteItem(id);
    // Optimistically remove from local state before the stream fires.
    state = state.whenData(
      (items) => items.where((i) => i.id != id).toList(),
    );
  }

  Future<void> updateItem(InboxItem item) async {
    await _repo.updateItem(item);
    state = state.whenData(
      (items) => [
        for (final i in items)
          if (i.id == item.id) item else i,
      ],
    );
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    state = const AsyncData([]);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repo.getAllItems);
  }
}

final inboxControllerProvider =
    AsyncNotifierProvider<InboxController, List<InboxItem>>(
  InboxController.new,
);

// ── Reactive stream provider ──────────────────────────────────────────────────

/// Emits a fresh list every time the SQLite table is mutated.
final inboxStreamProvider = StreamProvider<List<InboxItem>>((ref) {
  return ref.watch(inboxRepositoryProvider).watchAllItems();
});

// ── Filter / search providers ─────────────────────────────────────────────────

/// Notifier for the currently selected type filter.
class TypeFilterNotifier extends Notifier<ItemType?> {
  @override
  ItemType? build() => null;

  void setFilter(ItemType? type) => state = type;
}

/// Currently selected type filter (`null` = show all).
final typeFilterProvider = NotifierProvider<TypeFilterNotifier, ItemType?>(
  TypeFilterNotifier.new,
);

/// Notifier for the current search query string.
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

/// Current search query string.
final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

/// Derived view of the inbox after applying type filter and search query.
///
/// Downstream widgets watch this provider instead of [inboxControllerProvider]
/// directly, so filtering is free from UI logic.
final filteredInboxProvider = Provider<AsyncValue<List<InboxItem>>>((ref) {
  final allAsync = ref.watch(inboxControllerProvider);
  final typeFilter = ref.watch(typeFilterProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return allAsync.whenData((items) {
    var result = items;

    // Apply type filter.
    if (typeFilter != null) {
      result = result.where((i) => i.type == typeFilter).toList();
    }

    // Apply search query.
    if (query.isNotEmpty) {
      result = result.where((item) {
        return item.title.toLowerCase().contains(query) ||
            (item.url?.toLowerCase().contains(query) ?? false) ||
            (item.content?.toLowerCase().contains(query) ?? false) ||
            item.tags.any((t) => t.toLowerCase().contains(query));
      }).toList();
    }

    return result;
  });
});
