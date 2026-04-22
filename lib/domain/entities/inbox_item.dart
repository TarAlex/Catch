import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

part 'inbox_item.freezed.dart';

/// The central domain entity representing a captured piece of content.
///
/// Every field except [id], [type], [title], [createdAt] and [updatedAt]
/// is optional because not every share type provides every datum.
///
/// Run `dart run build_runner build` to regenerate `inbox_item.freezed.dart`.
@freezed
class InboxItem with _$InboxItem {
  const factory InboxItem({
    /// Stable UUID v4, set at creation time.
    required String id,

    /// Content category — drives vault routing and UI presentation.
    required ItemType type,

    /// Display title. For URLs: the domain or page title.
    /// For files: the original file name. For plain text: first line.
    required String title,

    /// ISO 8601 timestamp of when the item entered the inbox.
    required DateTime createdAt,

    /// ISO 8601 timestamp of the most recent metadata edit.
    required DateTime updatedAt,

    /// Raw text content (plain-text notes, extracted URL body, etc.).
    String? content,

    /// The shared URL, if [type] is [ItemType.url].
    String? url,

    /// Path to the cached file in app-internal storage (not the vault).
    String? localFilePath,

    /// MIME type of the attached binary, e.g. `image/jpeg`.
    String? mimeType,

    /// Original file name as received from the sharing app.
    String? originalFileName,

    /// Size of the binary file in bytes.
    int? fileSizeBytes,

    /// User-assigned tags.
    @Default([]) List<String> tags,

    /// User-written free-text comment / annotation.
    String? comment,

    /// Whether this item has been written to the vault folder.
    @Default(false) bool isVaultSynced,

    /// Arbitrary extra metadata (domain, exif, duration, …).
    @Default({}) Map<String, dynamic> metadata,
  }) = _InboxItem;

  // Private constructor required by freezed for custom getters.
  const InboxItem._();

  // ── Derived helpers ──────────────────────────────────────────────────────

  /// `true` when the item carries a local binary file.
  bool get hasFile => localFilePath != null;

  /// `true` when the item carries a URL.
  bool get hasUrl => url != null && url!.isNotEmpty;

  /// Domain extracted from [url], or empty string.
  String get domain {
    if (url == null) return '';
    try {
      return Uri.parse(url!).host.replaceFirst('www.', '');
    } catch (_) {
      return '';
    }
  }
}
