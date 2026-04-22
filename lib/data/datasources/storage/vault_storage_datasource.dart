import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_storage/shared_storage.dart' as saf;
import 'package:drop_to_knowledge/core/constants/app_constants.dart';
import 'package:drop_to_knowledge/core/constants/vault_constants.dart';
import 'package:drop_to_knowledge/core/errors/exceptions.dart';
import 'package:drop_to_knowledge/core/utils/file_utils.dart';
import 'package:drop_to_knowledge/core/utils/uuid_generator.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/entities/vault_config.dart';

/// Handles all file-system and SAF (Storage Access Framework) operations.
///
/// Android: uses [shared_storage] for persistent URI permissions so the
///   chosen vault folder survives app restarts.
/// iOS: falls back to app Documents directory via [dart:io] (SAF unavailable).
class VaultStorageDatasource {
  VaultStorageDatasource(this._prefs);

  final SharedPreferences _prefs;

  // ── Config persistence ───────────────────────────────────────────────────

  VaultConfig loadVaultConfig() {
    final uri = _prefs.getString(AppConstants.vaultUriKey);
    final path = _prefs.getString(AppConstants.vaultPathKey);
    return VaultConfig(
      vaultUri: uri,
      vaultDisplayPath: path,
      isConfigured: uri != null,
      // Actual permission check done lazily in [checkPermission].
      hasPermission: uri != null,
    );
  }

  Future<void> saveVaultConfig(VaultConfig config) async {
    if (config.vaultUri != null) {
      await _prefs.setString(AppConstants.vaultUriKey, config.vaultUri!);
    } else {
      await _prefs.remove(AppConstants.vaultUriKey);
    }
    if (config.vaultDisplayPath != null) {
      await _prefs.setString(AppConstants.vaultPathKey, config.vaultDisplayPath!);
    } else {
      await _prefs.remove(AppConstants.vaultPathKey);
    }
  }

  // ── Permission / folder picker ───────────────────────────────────────────

  /// Opens the system folder-picker.
  ///
  /// On Android, requests a persistent SAF URI permission so the app
  /// retains access across reboots without re-prompting the user.
  Future<VaultConfig?> requestVaultAccess() async {
    if (!Platform.isAndroid) {
      // On iOS we use the Documents directory; no picker needed.
      return _iosDefaultConfig();
    }

    try {
      final uri = await saf.openDocumentTree();
      if (uri == null) return null; // User cancelled.

      // Grant persistent read/write permission.
      await saf.takePersistableUriPermission(
        uri,
        mode: saf.UriPermissionMode.readAndWrite,
      );

      final displayPath = uri.path ?? uri.toString();
      return VaultConfig(
        vaultUri: uri.toString(),
        vaultDisplayPath: displayPath,
        isConfigured: true,
        hasPermission: true,
      );
    } catch (e) {
      throw StorageException('Failed to open folder picker.', cause: e);
    }
  }

  /// Verifies the app still holds a valid SAF permission for the stored URI.
  Future<bool> checkPermission() async {
    if (!Platform.isAndroid) return true;

    final uriString = _prefs.getString(AppConstants.vaultUriKey);
    if (uriString == null) return false;

    try {
      final uri = Uri.parse(uriString);
      final permissions = await saf.persistedUriPermissions();
      return permissions?.any(
            (p) => p.uri.toString() == uri.toString() && p.isWritePermission,
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  // ── File writing ──────────────────────────────────────────────────────────

  /// Writes [item] into the vault as a Markdown file plus any binary asset.
  ///
  /// Directory layout:
  /// ```
  /// Vault/
  ///   links/     YYYY-MM-DD_HH-mm-ss_<uuid>.md
  ///   images/    YYYY-MM-DD_HH-mm-ss_<uuid>.jpg
  ///              YYYY-MM-DD_HH-mm-ss_<uuid>.md   ← sidecar metadata
  ///   ...
  /// ```
  Future<String> writeItemToVault(InboxItem item) async {
    final config = loadVaultConfig();
    if (!config.isConfigured) throw const VaultNotConfiguredException();

    final uuid = UuidGenerator.v4();
    final mdFilename = FileUtils.vaultFileName(item.createdAt, uuid);
    final markdown = _buildMarkdown(item);

    if (Platform.isAndroid) {
      return _writeAndroid(config, item, uuid, mdFilename, markdown);
    } else {
      return _writeIos(item, uuid, mdFilename, markdown);
    }
  }

  // ── Android (SAF) ─────────────────────────────────────────────────────────

  Future<String> _writeAndroid(
    VaultConfig config,
    InboxItem item,
    String uuid,
    String mdFilename,
    String markdown,
  ) async {
    final rootUri = Uri.parse(config.vaultUri!);
    final subDir = item.type.vaultDirectory;

    try {
      // Resolve or create the subdirectory document tree.
      final dirUri = await _resolveOrCreateDir(rootUri, subDir);

      // Write the Markdown sidecar / note file.
      await saf.createFileAsString(
        dirUri,
        mimeType: 'text/markdown',
        displayName: mdFilename,
        content: markdown,
      );

      // Optionally copy the binary asset.
      if (item.hasFile && item.localFilePath != null) {
        final srcFile = File(item.localFilePath!);
        if (await srcFile.exists()) {
          final assetName = FileUtils.vaultAssetFileName(
            item.createdAt,
            uuid,
            item.originalFileName ?? mdFilename,
          );
          final bytes = await srcFile.readAsBytes();
          await saf.createFileAsBytes(
            dirUri,
            mimeType: item.mimeType ?? 'application/octet-stream',
            displayName: assetName,
            bytes: bytes,
          );
        }
      }

      return '$subDir/$mdFilename';
    } catch (e) {
      if (e is VaultNotConfiguredException || e is VaultPermissionException) {
        rethrow;
      }
      throw FileWriteException('$subDir/$mdFilename', cause: e);
    }
  }

  /// Returns (or creates) the SAF URI for `root/<subDir>`.
  Future<Uri> _resolveOrCreateDir(Uri rootUri, String subDir) async {
    // List children of the root to find an existing sub-folder.
    final children = await saf.listFiles(rootUri).toList();
    for (final child in children) {
      if (child.name == subDir && (child.isDirectory ?? false)) {
        return child.uri;
      }
    }
    // Sub-folder not found — create it.
    final created = await saf.createDirectory(rootUri, subDir);
    if (created == null) {
      throw StorageException('Could not create vault subdirectory: $subDir');
    }
    return created.uri;
  }

  // ── iOS (Documents directory fallback) ───────────────────────────────────

  Future<String> _writeIos(
    InboxItem item,
    String uuid,
    String mdFilename,
    String markdown,
  ) async {
    final docsDir = Directory(
      '${(await _prefs.getString(AppConstants.vaultPathKey)) ?? '.'}'
      '/${item.type.vaultDirectory}',
    );
    await docsDir.create(recursive: true);

    final mdFile = File('${docsDir.path}/$mdFilename');
    await mdFile.writeAsString(markdown, flush: true);

    if (item.hasFile && item.localFilePath != null) {
      final src = File(item.localFilePath!);
      if (await src.exists()) {
        final assetName = FileUtils.vaultAssetFileName(
          item.createdAt,
          uuid,
          item.originalFileName ?? mdFilename,
        );
        await src.copy('${docsDir.path}/$assetName');
      }
    }

    return '${item.type.vaultDirectory}/$mdFilename';
  }

  // ── iOS default config ────────────────────────────────────────────────────

  VaultConfig _iosDefaultConfig() {
    // On iOS the vault lives in the app's Documents directory.
    const path = 'Documents/DropToKnowledge';
    return const VaultConfig(
      vaultUri: path,
      vaultDisplayPath: 'On My iPhone / DropToKnowledge',
      isConfigured: true,
      hasPermission: true,
    );
  }

  // ── Markdown builder ──────────────────────────────────────────────────────

  String _buildMarkdown(InboxItem item) {
    final frontmatter = <String, dynamic>{
      VaultConstants.fmTitle: item.title,
      VaultConstants.fmType: item.type.value,
      VaultConstants.fmSaved: item.createdAt.toIso8601String(),
      if (item.tags.isNotEmpty) VaultConstants.fmTags: item.tags,
      if (item.url != null) VaultConstants.fmUrl: item.url,
      if (item.comment != null) VaultConstants.fmComment: item.comment,
      if (item.mimeType != null) VaultConstants.fmMimeType: item.mimeType,
      if (item.originalFileName != null)
        VaultConstants.fmOriginalName: item.originalFileName,
      if (item.fileSizeBytes != null)
        VaultConstants.fmFileSizeBytes: item.fileSizeBytes,
    };

    final buffer = StringBuffer(FileUtils.buildFrontmatter(frontmatter));

    if (item.url != null) {
      buffer.writeln('\n[${item.title}](${item.url})');
    }
    if (item.content != null && item.content!.isNotEmpty) {
      buffer.writeln('\n${item.content}');
    }
    if (item.comment != null && item.comment!.isNotEmpty) {
      buffer.writeln('\n---\n**Comment:** ${item.comment}');
    }

    return buffer.toString();
  }
}
