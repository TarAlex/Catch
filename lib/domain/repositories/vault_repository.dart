import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/entities/vault_config.dart';

/// Contract for vault-folder operations (SAF / file system).
///
/// Abstracts away the platform-specific Storage Access Framework so
/// higher layers can reason about the vault without knowing Android SAF.
abstract interface class VaultRepository {
  // ── Configuration ────────────────────────────────────────────────────────

  /// Loads the persisted [VaultConfig] from SharedPreferences.
  Future<VaultConfig> getVaultConfig();

  /// Persists [config] to SharedPreferences.
  Future<void> saveVaultConfig(VaultConfig config);

  // ── Permission ───────────────────────────────────────────────────────────

  /// Opens the system folder-picker and requests a persisted URI permission.
  ///
  /// Returns the updated [VaultConfig] if the user confirmed, or the
  /// existing config when they cancelled.
  Future<VaultConfig> requestVaultAccess();

  /// Verifies that the app still holds a valid permission for the stored URI.
  Future<bool> checkPermission();

  // ── File writing ──────────────────────────────────────────────────────────

  /// Writes [item] into the vault as a Markdown file (with YAML frontmatter)
  /// plus an optional copy of any binary asset.
  ///
  /// Returns the vault-relative path of the created `.md` file.
  /// Throws [VaultNotConfiguredException] or [VaultPermissionException]
  /// when the vault is not ready.
  Future<String> writeItemToVault(InboxItem item);

  // ── Introspection ────────────────────────────────────────────────────────

  /// Returns `true` when the vault root exists and is accessible.
  Future<bool> vaultExists();
}
