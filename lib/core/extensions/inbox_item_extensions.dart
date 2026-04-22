import 'package:drop_to_knowledge/core/utils/date_utils.dart';
import 'package:drop_to_knowledge/core/utils/file_utils.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

/// Derived helpers on [InboxItem] that don't belong on the entity itself
/// (they depend on utilities, not domain logic).
extension InboxItemExtensions on InboxItem {
  // ── Display strings ───────────────────────────────────────────────────────

  /// Human-readable relative timestamp: "Today at 14:30", "3 Jun", etc.
  String get relativeDate => DateUtils.relative(createdAt);

  /// Section-header label for grouping: "Today", "This week", "June 2024".
  String get groupLabel => DateUtils.groupHeader(createdAt);

  /// Human-readable file size: "204.8 KB", "1.0 MB".
  String get formattedSize => fileSizeBytes != null
      ? FileUtils.formatBytes(fileSizeBytes!)
      : '';

  // ── Subtitle for list tiles ───────────────────────────────────────────────

  /// A single-line subtitle appropriate for display in the inbox list.
  String get listSubtitle {
    if (type == ItemType.url) return domain;
    if (content != null && content!.isNotEmpty) {
      return content!.replaceAll('\n', ' ').trim();
    }
    if (originalFileName != null) return originalFileName!;
    return '';
  }

  // ── Tag helpers ───────────────────────────────────────────────────────────

  /// Tags formatted as `#flutter #dart`.
  String get tagLine => tags.map((t) => '#$t').join(' ');

  /// `true` when the item has at least one tag.
  bool get hasTags => tags.isNotEmpty;

  // ── State predicates ──────────────────────────────────────────────────────

  /// `true` when the item has been annotated (has tags or a comment).
  bool get isAnnotated => hasTags || (comment != null && comment!.isNotEmpty);

  /// `true` when the item carries any binary file (cached locally).
  bool get hasCachedFile =>
      localFilePath != null && localFilePath!.isNotEmpty;

  /// `true` for media types that can be played or previewed in-app.
  bool get isPreviewable =>
      type == ItemType.image ||
      type == ItemType.note ||
      type == ItemType.url;

  // ── Metadata accessors ────────────────────────────────────────────────────

  /// Duration in milliseconds from [metadata], or `null`.
  int? get durationMs => metadata['duration_ms'] as int?;

  /// Thumbnail path from [metadata], or `null`.
  String? get thumbnailPath => metadata['thumbnail'] as String?;
}
