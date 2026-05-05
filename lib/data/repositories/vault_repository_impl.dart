import 'package:catch_app/core/errors/exceptions.dart';
import 'package:catch_app/core/errors/failures.dart';
import 'package:catch_app/data/datasources/storage/vault_storage_datasource.dart';
import 'package:catch_app/domain/entities/inbox_item.dart';
import 'package:catch_app/domain/entities/vault_config.dart';
import 'package:catch_app/domain/repositories/vault_repository.dart';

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

  // ── Permission / initialization ──────────────────────────────────────────

  @override
  Future<VaultConfig> ensureDefaultVault() async {
    try {
      return await _datasource.ensureDefaultVault();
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
