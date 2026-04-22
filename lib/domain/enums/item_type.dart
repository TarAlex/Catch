import 'package:drop_to_knowledge/core/constants/vault_constants.dart';
import 'package:drop_to_knowledge/core/utils/file_utils.dart';

/// The content category of a shared item.
///
/// Drives vault subdirectory routing, badge colors, and filter UI.
enum ItemType {
  url,
  note,
  image,
  document,
  audio,
  video,
  unknown;

  // ── Human-readable label ─────────────────────────────────────────────────

  String get label => switch (this) {
        ItemType.url => 'Link',
        ItemType.note => 'Note',
        ItemType.image => 'Image',
        ItemType.document => 'Document',
        ItemType.audio => 'Audio',
        ItemType.video => 'Video',
        ItemType.unknown => 'Unknown',
      };

  // ── Vault routing ────────────────────────────────────────────────────────

  String get vaultDirectory => switch (this) {
        ItemType.url => VaultConstants.linksDir,
        ItemType.note => VaultConstants.notesDir,
        ItemType.image => VaultConstants.imagesDir,
        ItemType.document => VaultConstants.documentsDir,
        ItemType.audio => VaultConstants.audioDir,
        ItemType.video => VaultConstants.videoDir,
        ItemType.unknown => VaultConstants.unknownDir,
      };

  // ── Serialisation ─────────────────────────────────────────────────────────

  String get value => name;

  static ItemType fromValue(String value) =>
      ItemType.values.firstWhere(
        (t) => t.name == value,
        orElse: () => ItemType.unknown,
      );

  // ── Inference from MIME type ─────────────────────────────────────────────

  /// Derives an [ItemType] from a MIME string.
  static ItemType fromMime(String? mimeType) {
    if (mimeType == null) return ItemType.unknown;
    if (FileUtils.isImage(mimeType)) return ItemType.image;
    if (FileUtils.isAudio(mimeType)) return ItemType.audio;
    if (FileUtils.isVideo(mimeType)) return ItemType.video;
    if (FileUtils.isPdf(mimeType)) return ItemType.document;
    if (mimeType.startsWith('text/')) return ItemType.note;
    if (mimeType.contains('word') ||
        mimeType.contains('excel') ||
        mimeType.contains('spreadsheet') ||
        mimeType.contains('presentation')) {
      return ItemType.document;
    }
    return ItemType.unknown;
  }
}
