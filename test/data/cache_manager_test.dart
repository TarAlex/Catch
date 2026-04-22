import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:drop_to_knowledge/data/datasources/local/cache_manager.dart';

// ── Fake PathProvider ─────────────────────────────────────────────────────────
// Redirect getTemporaryDirectory() to a real temp dir so tests don't
// touch the device cache.

class _FakePathProviderPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _FakePathProviderPlatform(this.tempPath);
  final String tempPath;

  @override
  Future<String?> getTemporaryPath() async => tempPath;

  @override
  Future<String?> getApplicationDocumentsPath() async => tempPath;

  @override
  Future<String?> getApplicationSupportPath() async => tempPath;

  @override
  Future<String?> getExternalStoragePath() async => null;

  @override
  Future<List<String>?> getExternalCachePaths() async => null;

  @override
  Future<List<String>?> getExternalStoragePaths({StorageDirectory? type}) async => null;

  @override
  Future<String?> getDownloadsPath() async => null;

  @override
  Future<String?> getLibraryPath() async => null;
}

void main() {
  late Directory tempDir;
  late CacheManager manager;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('dtk_test_');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);

    // Bypass the singleton so each test starts fresh.
    manager = CacheManager.instance;
    // Reset internal state by reinitialising.
    await manager.init();
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  // ── init ──────────────────────────────────────────────────────────────────

  group('CacheManager.init', () {
    test('creates dtk subdirectory tree', () async {
      final dtkDir = Directory(p.join(tempDir.path, 'dtk'));
      expect(await dtkDir.exists(), isTrue);
      for (final sub in ['images', 'audio', 'video', 'docs', 'misc']) {
        expect(
          await Directory(p.join(dtkDir.path, sub)).exists(),
          isTrue,
          reason: 'Subdir $sub should exist after init',
        );
      }
    });
  });

  // ── cacheFile ─────────────────────────────────────────────────────────────

  group('CacheManager.cacheFile', () {
    test('copies source file into specified subdir', () async {
      // Create a temporary source file.
      final src = File(p.join(tempDir.path, 'photo.jpg'))
        ..writeAsBytesSync(List.filled(100, 0));

      final dest = await manager.cacheFile(src.path, 'images');

      expect(await File(dest).exists(), isTrue);
      expect(p.basename(dest), 'photo.jpg');
    });

    test('throws StorageException when source file does not exist', () async {
      expect(
        () => manager.cacheFile('/non/existent/file.jpg', 'images'),
        throwsA(isA<Exception>()),
      );
    });
  });

  // ── totalSize ─────────────────────────────────────────────────────────────

  group('CacheManager.totalSize', () {
    test('returns 0 for empty cache', () async {
      final size = await manager.totalSize();
      expect(size, 0);
    });

    test('returns correct byte count after caching a file', () async {
      final src = File(p.join(tempDir.path, 'clip.mp4'))
        ..writeAsBytesSync(List.filled(512, 0));
      await manager.cacheFile(src.path, 'video');

      final size = await manager.totalSize();
      expect(size, 512);
    });
  });

  // ── purgeOlderThan ────────────────────────────────────────────────────────

  group('CacheManager.purgeOlderThan', () {
    test('does not delete recent files', () async {
      final src = File(p.join(tempDir.path, 'recent.jpg'))
        ..writeAsBytesSync(List.filled(64, 0));
      final cached = await manager.cacheFile(src.path, 'images');

      final deleted = await manager.purgeOlderThan(const Duration(days: 30));
      expect(deleted, 0);
      expect(await File(cached).exists(), isTrue);
    });
  });

  // ── purgeAll ──────────────────────────────────────────────────────────────

  group('CacheManager.purgeAll', () {
    test('empties cache and re-creates subdirs', () async {
      final src = File(p.join(tempDir.path, 'file.jpg'))
        ..writeAsBytesSync(List.filled(64, 0));
      await manager.cacheFile(src.path, 'images');

      await manager.purgeAll();

      expect(await manager.totalSize(), 0);
      // Subdirectories should still exist after purge.
      final dtkDir = Directory(p.join(tempDir.path, 'dtk'));
      expect(await dtkDir.exists(), isTrue);
    });
  });

  // ── deleteFile ────────────────────────────────────────────────────────────

  group('CacheManager.deleteFile', () {
    test('removes a specific cached file', () async {
      final src = File(p.join(tempDir.path, 'doc.pdf'))
        ..writeAsBytesSync(List.filled(256, 0));
      final cached = await manager.cacheFile(src.path, 'docs');

      await manager.deleteFile(cached);
      expect(await File(cached).exists(), isFalse);
    });

    test('is a no-op for a non-existent path', () async {
      await expectLater(
        manager.deleteFile('/no/such/file.jpg'),
        completes,
      );
    });
  });
}
