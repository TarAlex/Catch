import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:catch_app/core/constants/app_constants.dart';
import 'package:catch_app/core/constants/vault_constants.dart';
import 'package:catch_app/core/errors/exceptions.dart';
import 'package:catch_app/core/utils/file_utils.dart';
import 'package:catch_app/core/utils/uuid_generator.dart';
import 'package:catch_app/domain/entities/inbox_item.dart';
import 'package:catch_app/domain/entities/vault_config.dart';

/// Handles file-system operations for the local vault.
///
/// Stores files in the app's persistent application documents directory.
class VaultStorageDatasource {
  VaultStorageDatasource(this._prefs);

  final SharedPreferences _prefs;

  // ── Config persistence ───────────────────────────────────────────────────

  VaultConfig loadVaultConfig() {
    final path = _prefs.getString(AppConstants.vaultPathKey);
    return VaultConfig(
      vaultUri: path, // For local storage, URI and Path are the same.
      vaultDisplayPath: path,
      isConfigured: path != null,
      hasPermission: true, // Local app storage always has permission.
    );
  }

  Future<void> saveVaultConfig(VaultConfig config) async {
    if (config.vaultDisplayPath != null) {
      await _prefs.setString(
          AppConstants.vaultPathKey, config.vaultDisplayPath!);
      // Also sync URI for backward compatibility if needed.
      await _prefs.setString(
          AppConstants.vaultUriKey, config.vaultDisplayPath!);
    } else {
      await _prefs.remove(AppConstants.vaultPathKey);
      await _prefs.remove(AppConstants.vaultUriKey);
    }
  }

  // ── Folder management ───────────────────────────────────────────────────

  /// Ensures the default vault folder exists and returns its config.
  Future<VaultConfig> ensureDefaultVault() async {
    final docsDir = await getApplicationDocumentsDirectory();
    final vaultPath = '${docsDir.path}/CatchVault';
    final vaultDir = Directory(vaultPath);

    if (!await vaultDir.exists()) {
      await vaultDir.create(recursive: true);
    }

    final config = VaultConfig(
      vaultUri: vaultPath,
      vaultDisplayPath: vaultPath,
      isConfigured: true,
      hasPermission: true,
    );

    await saveVaultConfig(config);
    return config;
  }

  /// Verification check for local storage (always true if configured).
  Future<bool> checkPermission() async {
    final path = _prefs.getString(AppConstants.vaultPathKey);
    if (path == null) return false;
    return Directory(path).exists();
  }

  // ── File writing ──────────────────────────────────────────────────────────

  /// Writes [item] into the vault as a Markdown file plus any binary asset.
  Future<String> writeItemToVault(InboxItem item) async {
    var config = loadVaultConfig();
    if (!config.isConfigured) {
      config = await ensureDefaultVault();
    }

    final uuid = UuidGenerator.v4();
    final mdFilename = FileUtils.vaultFileName(item.createdAt, uuid);
    final markdown = _buildMarkdown(item);

    final baseDir = Directory(config.vaultDisplayPath!);
    final subDirName = item.type.vaultDirectory;
    final targetDir = Directory('${baseDir.path}/$subDirName');

    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    // Write Markdown file
    final mdFile = File('${targetDir.path}/$mdFilename');
    await mdFile.writeAsString(markdown, flush: true);

    // Copy binary asset if present
    if (item.hasFile && item.localFilePath != null) {
      final srcFile = File(item.localFilePath!);
      if (await srcFile.exists()) {
        final assetName = FileUtils.vaultAssetFileName(
          item.createdAt,
          uuid,
          item.originalFileName ?? mdFilename,
        );
        await srcFile.copy('${targetDir.path}/$assetName');
      }
    }

    return '$subDirName/$mdFilename';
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
