import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:catch_app/application/providers/core_providers.dart';
import 'package:catch_app/domain/entities/vault_config.dart';
import 'package:catch_app/domain/repositories/vault_repository.dart';

// ── Controller ────────────────────────────────────────────────────────────────

/// Manages vault configuration state and exposes vault-related actions.
class VaultConfigNotifier extends AsyncNotifier<VaultConfig> {
  late VaultRepository _repo;

  @override
  Future<VaultConfig> build() async {
    _repo = ref.watch(vaultRepositoryProvider);
    return _repo.getVaultConfig();
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  /// Ensures the default local vault exists and updates state.
  Future<void> ensureDefaultVault() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repo.ensureDefaultVault);
  }

  /// Re-checks whether the vault folder exists.
  Future<void> verifyPermission() async {
    final current = state.value ?? VaultConfig.empty;
    final exists = await _repo.checkPermission();
    state = AsyncData(current.copyWith(hasPermission: exists));
  }

  /// Writes [item] to the vault and returns the vault-relative path.
  ///
  /// Throws if the vault is not ready (caller should check [VaultConfig.isReady]).
  Future<String> syncItemToVault(
    dynamic item, // InboxItem — typed as dynamic to avoid circular imports
  ) async {
    return _repo.writeItemToVault(item);
  }

  /// Removes vault configuration (i.e. "forget this folder").
  Future<void> clearVaultConfig() async {
    await _repo.saveVaultConfig(VaultConfig.empty);
    state = const AsyncData(VaultConfig.empty);
  }
}

final vaultConfigProvider =
    AsyncNotifierProvider<VaultConfigNotifier, VaultConfig>(
  VaultConfigNotifier.new,
);

// ── Derived providers ─────────────────────────────────────────────────────────

/// `true` when the vault is configured and the app has a live permission.
final isVaultReadyProvider = Provider<bool>((ref) {
  return ref.watch(vaultConfigProvider).value?.isReady ?? false;
});

/// Human-readable vault path for display in the Settings screen.
final vaultDisplayPathProvider = Provider<String>((ref) {
  final config = ref.watch(vaultConfigProvider).value;
  return config?.vaultDisplayPath ?? 'No folder selected';
});
