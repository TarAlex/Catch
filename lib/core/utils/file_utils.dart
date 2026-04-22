import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import 'package:drop_to_knowledge/core/constants/vault_constants.dart';

/// Pure utility functions for file and path operations.
abstract final class FileUtils {
  FileUtils._();

  static final DateFormat _dateFormat =
      DateFormat(VaultConstants.fileDatePattern);

  // ── Filename generation ──────────────────────────────────────────────────

  /// Produces a deterministic vault filename: `YYYY-MM-DD_HH-mm-ss_<uuid>.md`
  static String vaultFileName(DateTime dateTime, String uuid) {
    final datePart = _dateFormat.format(dateTime);
    return '${datePart}_$uuid${VaultConstants.mdExtension}';
  }

  /// Produces a vault filename for a binary asset (e.g. image, pdf).
  static String vaultAssetFileName(
    DateTime dateTime,
    String uuid,
    String originalName,
  ) {
    final datePart = _dateFormat.format(dateTime);
    final ext = extensionFromPath(originalName);
    return '${datePart}_$uuid$ext';
  }

  // ── MIME / extension helpers ─────────────────────────────────────────────

  /// Returns the MIME type for a file path, or `application/octet-stream`.
  static String mimeTypeFromPath(String path) =>
      lookupMimeType(path) ?? 'application/octet-stream';

  /// Returns the file extension including the leading dot, e.g. `.jpg`.
  static String extensionFromPath(String path) {
    final idx = path.lastIndexOf('.');
    return idx != -1 ? path.substring(idx).toLowerCase() : '';
  }

  /// Whether a MIME type represents an image.
  static bool isImage(String mimeType) => mimeType.startsWith('image/');

  /// Whether a MIME type represents audio.
  static bool isAudio(String mimeType) => mimeType.startsWith('audio/');

  /// Whether a MIME type represents video.
  static bool isVideo(String mimeType) => mimeType.startsWith('video/');

  /// Whether a MIME type represents a PDF document.
  static bool isPdf(String mimeType) => mimeType == 'application/pdf';

  // ── Human-readable size ──────────────────────────────────────────────────

  /// Formats bytes into a human-readable string: `12.3 MB`.
  static String formatBytes(int bytes, {int decimals = 1}) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (bytes.bitLength - 1) ~/ 10;
    final clamped = i.clamp(0, suffixes.length - 1);
    final value = bytes / (1 << (clamped * 10));
    return '${value.toStringAsFixed(decimals)} ${suffixes[clamped]}';
  }

  // ── YAML frontmatter builder ─────────────────────────────────────────────

  /// Produces a YAML frontmatter block for a Markdown vault file.
  ///
  /// Example output:
  /// ```markdown
  /// ---
  /// title: "Example"
  /// type: url
  /// saved: 2024-06-15T14:30:00
  /// tags: [flutter, research]
  /// ---
  /// ```
  static String buildFrontmatter(Map<String, dynamic> fields) {
    final buffer = StringBuffer('---\n');
    for (final entry in fields.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (value is String) {
        // Quote strings that contain special YAML characters
        final escaped = value.replaceAll('"', r'\"');
        buffer.writeln('${entry.key}: "$escaped"');
      } else if (value is List) {
        final items = value.map((e) => e.toString()).join(', ');
        buffer.writeln('${entry.key}: [$items]');
      } else {
        buffer.writeln('${entry.key}: $value');
      }
    }
    buffer.write('---\n');
    return buffer.toString();
  }
}
