/// Extension methods on [String] used throughout the app.
extension StringExtensions on String {
  // ── URL helpers ──────────────────────────────────────────────────────────

  /// Returns `true` if this string is a valid HTTP(S) URL.
  bool get isUrl {
    if (isEmpty) return false;
    final uri = Uri.tryParse(this);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  /// Extracts the host from a URL string, stripping the `www.` prefix.
  /// Returns an empty string for non-URL strings.
  String get urlDomain {
    final uri = Uri.tryParse(this);
    if (uri == null || uri.host.isEmpty) return '';
    return uri.host.replaceFirst('www.', '');
  }

  // ── Text helpers ─────────────────────────────────────────────────────────

  /// Truncates to [maxLength] characters, appending [ellipsis] if trimmed.
  String truncate(int maxLength, {String ellipsis = '…'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - ellipsis.length)}$ellipsis';
  }

  /// Returns the first non-empty line, or the full string if single-line.
  String get firstLine {
    final lines = split('\n').where((l) => l.trim().isNotEmpty);
    return lines.isEmpty ? this : lines.first.trim();
  }

  /// Converts to a lowercase hyphen-separated slug: `"Hello World"` → `"hello-world"`.
  String get slug => trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^\w\s-]'), '')
      .replaceAll(RegExp(r'[\s_]+'), '-')
      .replaceAll(RegExp(r'-+'), '-');

  /// Returns `true` if the string contains only whitespace or is empty.
  bool get isBlank => trim().isEmpty;

  /// Returns `null` if the string [isBlank], otherwise returns `this`.
  String? get nullIfBlank => isBlank ? null : this;

  // ── Capitalisation ────────────────────────────────────────────────────────

  /// Capitalises the first character: `"hello"` → `"Hello"`.
  String get capitalised {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  // ── File path helpers ─────────────────────────────────────────────────────

  /// Returns the file extension including the dot, e.g. `".jpg"`.
  String get fileExtension {
    final idx = lastIndexOf('.');
    return idx != -1 ? substring(idx).toLowerCase() : '';
  }

  /// Returns the filename component of a path: `"/cache/photo.jpg"` → `"photo.jpg"`.
  String get fileName => split('/').last;

  /// Returns the filename without extension: `"photo.jpg"` → `"photo"`.
  String get fileNameWithoutExtension {
    final name = fileName;
    final idx = name.lastIndexOf('.');
    return idx != -1 ? name.substring(0, idx) : name;
  }
}

/// Nullable [String] extensions.
extension NullableStringExtensions on String? {
  /// Returns the value or an empty string.
  String get orEmpty => this ?? '';

  /// Returns `true` when null or blank.
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
}
