import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:drop_to_knowledge/core/errors/exceptions.dart';

/// Manages the app-internal file cache for shared media.
///
/// Incoming files from the share sheet land in a temp location controlled
/// by `receive_sharing_intent`. [CacheManager] copies them into the app's
/// own cache directory so they persist even after the sharing app is dismissed,
/// and provides a method to purge old entries.
///
/// Directory structure inside the app cache:
/// ```
/// <app_cache>/dtk/
///   images/  <uuid>.<ext>
///   audio/   <uuid>.<ext>
///   video/   <uuid>.<ext>
///   docs/    <uuid>.<ext>
/// ```
class CacheManager {
  CacheManager._();

  static final CacheManager instance = CacheManager._();

  static const _rootDir = 'dtk';
  static const _subDirs = ['images', 'audio', 'video', 'docs', 'misc'];

  Directory? _cacheRoot;

  // ── Initialisation ────────────────────────────────────────────────────────

  /// Ensures the cache directory tree exists. Call once at app startup.
  Future<void> init() async {
    final base = await getTemporaryDirectory();
    _cacheRoot = Directory(p.join(base.path, _rootDir));

    for (final sub in _subDirs) {
      await Directory(p.join(_cacheRoot!.path, sub))
          .create(recursive: true);
    }
  }

  // ── Copy ──────────────────────────────────────────────────────────────────

  /// Copies [sourcePath] into the appropriate cache subdirectory.
  ///
  /// Returns the new path inside the cache directory.
  /// Throws [StorageException] if the source file does not exist.
  Future<String> cacheFile(String sourcePath, String subDir) async {
    await _ensureInit();

    final src = File(sourcePath);
    if (!await src.exists()) {
      throw StorageException('Source file not found: $sourcePath');
    }

    final dest = Directory(p.join(_cacheRoot!.path, subDir));
    if (!await dest.exists()) await dest.create(recursive: true);

    final fileName = p.basename(sourcePath);
    final destFile = File(p.join(dest.path, fileName));

    // Avoid redundant copies when file is already in our cache.
    if (await destFile.exists() &&
        await destFile.length() == await src.length()) {
      return destFile.path;
    }

    await src.copy(destFile.path);
    return destFile.path;
  }

  // ── Info ──────────────────────────────────────────────────────────────────

  /// Returns the total size in bytes of all cached files.
  Future<int> totalSize() async {
    await _ensureInit();
    var total = 0;
    await for (final entity
        in _cacheRoot!.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }

  // ── Purge ─────────────────────────────────────────────────────────────────

  /// Deletes cached files older than [maxAge].
  ///
  /// Items that have already been synced to the vault should be purged
  /// to free space. The inbox database entry is not affected.
  Future<int> purgeOlderThan(Duration maxAge) async {
    await _ensureInit();
    final cutoff = DateTime.now().subtract(maxAge);
    var count = 0;
    await for (final entity
        in _cacheRoot!.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        final stat = await entity.stat();
        if (stat.modified.isBefore(cutoff)) {
          await entity.delete();
          count++;
        }
      }
    }
    return count;
  }

  /// Deletes a single cached file by path. No-op if the file doesn't exist.
  Future<void> deleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  /// Wipes the entire cache directory. Use sparingly.
  Future<void> purgeAll() async {
    await _ensureInit();
    if (await _cacheRoot!.exists()) {
      await _cacheRoot!.delete(recursive: true);
      await _cacheRoot!.create(recursive: true);
    }
    // Re-create subdirectories.
    for (final sub in _subDirs) {
      await Directory(p.join(_cacheRoot!.path, sub)).create(recursive: true);
    }
  }

  // ── Internal ─────────────────────────────────────────────────────────────

  Future<void> _ensureInit() async {
    if (_cacheRoot == null) await init();
  }
}
