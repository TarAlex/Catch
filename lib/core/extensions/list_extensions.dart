/// Generic list utilities used across the app.
extension ListExtensions<T> on List<T> {
  // ── Grouping ──────────────────────────────────────────────────────────────

  /// Groups list items by the key returned by [keyOf].
  ///
  /// Preserves insertion order of first occurrences.
  /// ```dart
  /// items.groupBy((i) => i.type) // Map<ItemType, List<InboxItem>>
  /// ```
  Map<K, List<T>> groupBy<K>(K Function(T element) keyOf) {
    final result = <K, List<T>>{};
    for (final element in this) {
      result.putIfAbsent(keyOf(element), () => []).add(element);
    }
    return result;
  }

  // ── Deduplication ─────────────────────────────────────────────────────────

  /// Returns a new list containing only distinct elements by [keyOf].
  ///
  /// First occurrence wins.
  List<T> distinctBy<K>(K Function(T element) keyOf) {
    final seen = <K>{};
    return where((e) => seen.add(keyOf(e))).toList();
  }

  // ── Chunking ──────────────────────────────────────────────────────────────

  /// Splits the list into sub-lists of [size] elements.
  ///
  /// The last chunk may be smaller if the list length is not divisible by [size].
  List<List<T>> chunked(int size) {
    assert(size > 0, 'Chunk size must be positive.');
    final result = <List<T>>[];
    for (var i = 0; i < length; i += size) {
      result.add(sublist(i, (i + size).clamp(0, length)));
    }
    return result;
  }

  // ── Safe access ───────────────────────────────────────────────────────────

  /// Returns the first element matching [test], or `null`.
  T? firstWhereOrNull(bool Function(T element) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }

  /// Returns the element at [index], or [fallback] when out of bounds.
  T? getOrNull(int index) =>
      index >= 0 && index < length ? this[index] : null;

  // ── Convenience ───────────────────────────────────────────────────────────

  /// Returns `true` when the list is not null and not empty.
  bool get isNotNullOrEmpty => isNotEmpty;

  /// Inserts [separator] between each pair of adjacent elements.
  List<T> intersperse(T separator) {
    if (length <= 1) return toList();
    final result = <T>[];
    for (var i = 0; i < length; i++) {
      result.add(this[i]);
      if (i < length - 1) result.add(separator);
    }
    return result;
  }
}

/// Nullable list extensions.
extension NullableListExtensions<T> on List<T>? {
  /// Returns this list or an empty list if null.
  List<T> get orEmpty => this ?? const [];

  /// Returns `true` when null or empty.
  bool get isNullOrEmpty => this == null || this!.isEmpty;
}
