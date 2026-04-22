/// All constants scoped to the Vault (the user-chosen local folder).
abstract final class VaultConstants {
  VaultConstants._();

  // ── Vault subdirectory names ────────────────────────────────────────────
  static const String linksDir = 'links';
  static const String notesDir = 'notes';
  static const String imagesDir = 'images';
  static const String documentsDir = 'documents';
  static const String audioDir = 'audio';
  static const String videoDir = 'video';
  static const String unknownDir = 'misc';

  // ── File naming ─────────────────────────────────────────────────────────
  /// Intl DateFormat pattern: `2024-06-15_14-30-00`
  static const String fileDatePattern = 'yyyy-MM-dd_HH-mm-ss';
  static const String mdExtension = '.md';

  // ── YAML frontmatter keys ────────────────────────────────────────────────
  static const String fmTitle = 'title';
  static const String fmType = 'type';
  static const String fmSaved = 'saved';
  static const String fmTags = 'tags';
  static const String fmUrl = 'url';
  static const String fmComment = 'comment';
  static const String fmMimeType = 'mime_type';
  static const String fmOriginalName = 'original_name';
  static const String fmFileSizeBytes = 'file_size_bytes';
}
