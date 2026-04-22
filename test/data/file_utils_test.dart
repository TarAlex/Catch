import 'package:flutter_test/flutter_test.dart';
import 'package:drop_to_knowledge/core/utils/file_utils.dart';

void main() {
  final dt = DateTime(2024, 6, 15, 14, 30, 5);
  const uuid = '550e8400-e29b-41d4-a716-446655440000';

  // ── vaultFileName ─────────────────────────────────────────────────────────

  group('vaultFileName', () {
    test('produces correct pattern', () {
      final name = FileUtils.vaultFileName(dt, uuid);
      expect(name, '2024-06-15_14-30-05_$uuid.md');
    });

    test('always ends with .md', () {
      expect(FileUtils.vaultFileName(dt, uuid), endsWith('.md'));
    });
  });

  // ── vaultAssetFileName ────────────────────────────────────────────────────

  group('vaultAssetFileName', () {
    test('preserves original extension', () {
      final name = FileUtils.vaultAssetFileName(dt, uuid, 'photo.jpg');
      expect(name, '2024-06-15_14-30-05_$uuid.jpg');
    });

    test('lowercases extension', () {
      final name = FileUtils.vaultAssetFileName(dt, uuid, 'UPPER.PNG');
      expect(name, endsWith('.png'));
    });

    test('handles path with directories', () {
      final name = FileUtils.vaultAssetFileName(dt, uuid, '/cache/dir/clip.mp4');
      expect(name, endsWith('.mp4'));
    });

    test('produces empty extension for extensionless files', () {
      final name = FileUtils.vaultAssetFileName(dt, uuid, 'noext');
      expect(name, '2024-06-15_14-30-05_$uuid');
    });
  });

  // ── mimeTypeFromPath ──────────────────────────────────────────────────────

  group('mimeTypeFromPath', () {
    test('.jpg → image/jpeg', () {
      expect(FileUtils.mimeTypeFromPath('file.jpg'), 'image/jpeg');
    });
    test('.png → image/png', () {
      expect(FileUtils.mimeTypeFromPath('photo.png'), 'image/png');
    });
    test('.mp3 → audio/mpeg', () {
      expect(FileUtils.mimeTypeFromPath('track.mp3'), 'audio/mpeg');
    });
    test('.pdf → application/pdf', () {
      expect(FileUtils.mimeTypeFromPath('doc.pdf'), 'application/pdf');
    });
    test('unknown extension → application/octet-stream', () {
      expect(FileUtils.mimeTypeFromPath('file.xyz123'), 'application/octet-stream');
    });
  });

  // ── isImage / isAudio / isVideo / isPdf ───────────────────────────────────

  group('MIME type predicates', () {
    test('isImage true for image/*', () {
      expect(FileUtils.isImage('image/jpeg'), isTrue);
      expect(FileUtils.isImage('image/png'), isTrue);
    });
    test('isImage false for audio', () {
      expect(FileUtils.isImage('audio/mpeg'), isFalse);
    });
    test('isAudio true for audio/*', () {
      expect(FileUtils.isAudio('audio/mpeg'), isTrue);
    });
    test('isVideo true for video/*', () {
      expect(FileUtils.isVideo('video/mp4'), isTrue);
    });
    test('isPdf true only for application/pdf', () {
      expect(FileUtils.isPdf('application/pdf'), isTrue);
      expect(FileUtils.isPdf('application/json'), isFalse);
    });
  });

  // ── formatBytes ───────────────────────────────────────────────────────────

  group('formatBytes', () {
    test('zero bytes', () => expect(FileUtils.formatBytes(0), '0 B'));
    test('bytes < 1 KB', () => expect(FileUtils.formatBytes(512), '512.0 B'));
    test('1024 bytes → 1.0 KB', () => expect(FileUtils.formatBytes(1024), '1.0 KB'));
    test('megabytes', () => expect(FileUtils.formatBytes(1048576), '1.0 MB'));
    test('gigabytes', () {
      expect(FileUtils.formatBytes(1073741824), '1.0 GB');
    });
    test('respects decimals param', () {
      expect(FileUtils.formatBytes(1536, decimals: 2), '1.50 KB');
    });
  });

  // ── buildFrontmatter ──────────────────────────────────────────────────────

  group('buildFrontmatter', () {
    test('wraps in triple-dash delimiters', () {
      final fm = FileUtils.buildFrontmatter({'title': 'Hello'});
      expect(fm, startsWith('---\n'));
      expect(fm, endsWith('---\n'));
    });

    test('quotes string values', () {
      final fm = FileUtils.buildFrontmatter({'title': 'My Item'});
      expect(fm, contains('title: "My Item"'));
    });

    test('escapes double quotes in string values', () {
      final fm = FileUtils.buildFrontmatter({'title': 'He said "hello"'});
      expect(fm, contains(r'\"hello\"'));
    });

    test('formats list values as [a, b, c]', () {
      final fm = FileUtils.buildFrontmatter({
        'tags': ['flutter', 'dart'],
      });
      expect(fm, contains('tags: [flutter, dart]'));
    });

    test('omits null values', () {
      final fm = FileUtils.buildFrontmatter({'title': 'Hello', 'url': null});
      expect(fm, isNot(contains('url:')));
    });

    test('writes non-string scalars without quotes', () {
      final fm = FileUtils.buildFrontmatter({'size': 1024});
      expect(fm, contains('size: 1024'));
      expect(fm, isNot(contains('"1024"')));
    });
  });
}
