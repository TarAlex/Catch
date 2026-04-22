import 'package:drop_to_knowledge/core/errors/exceptions.dart';
import 'package:drop_to_knowledge/core/errors/failures.dart';
import 'package:drop_to_knowledge/data/datasources/storage/vault_storage_datasource.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/entities/vault_config.dart';
import 'package:drop_to_knowledge/domain/repositories/vault_repository.dart';

/// Concrete [VaultRepository] backed by [VaultStorageDatasource].
class VaultRepositoryImpl implements VaultRepository {
  VaultRepositoryImpl(this._datasource);

  final VaultStorageDatasource _datasource;

  // ── Config ────────────────────────────────────────────────────────────────

  @override
  Future<VaultConfig> getVaultConfig() async {
    try {
      return _datasource.loadVaultConfig();
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  @override
  Future<void> saveVaultConfig(VaultConfig config) async {
    try {
      await _datasource.saveVaultConfig(config);
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  // ── Permission / picker ───────────────────────────────────────────────────

  @override
  Future<VaultConfig> requestVaultAccess() async {
    try {
      final updated = await _datasource.requestVaultAccess();
      if (updated == null) {
        // User cancelled — return existing config unchanged.
        return _datasource.loadVaultConfig();
      }
      await _datasource.saveVaultConfig(updated);
      return updated;
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  @override
  Future<bool> checkPermission() async {
    try {
      return await _datasource.checkPermission();
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  @override
  Future<String> writeItemToVault(InboxItem item) async {
    try {
      return await _datasource.writeItemToVault(item);
    } on AppException catch (e) {
      throw Failure.fromException(e);
    }
  }

  // ── Introspection ─────────────────────────────────────────────────────────

  @override
  Future<bool> vaultExists() async {
    try {
      final config = _datasource.loadVaultConfig();
      if (!config.isConfigured) return false;
      return await _datasource.checkPermission();
    } catch (_) {
      return false;
    }
  }
}
