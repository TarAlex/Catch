import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drop_to_knowledge/application/providers/core_providers.dart';
import 'package:drop_to_knowledge/domain/entities/vault_config.dart';
import 'package:drop_to_knowledge/domain/repositories/vault_repository.dart';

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

  /// Opens the system folder-picker and updates state with the result.
  Future<void> requestAccess() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repo.requestVaultAccess);
  }

  /// Re-checks whether the app still holds a valid permission.
  Future<void> verifyPermission() async {
    final current = state.valueOrNull ?? VaultConfig.empty;
    final hasPermission = await _repo.checkPermission();
    state = AsyncData(current.copyWith(hasPermission: hasPermission));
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
  return ref.watch(vaultConfigProvider).valueOrNull?.isReady ?? false;
});

/// Human-readable vault path for display in the Settings screen.
final vaultDisplayPathProvider = Provider<String>((ref) {
  final config = ref.watch(vaultConfigProvider).valueOrNull;
  return config?.vaultDisplayPath ?? 'No folder selected';
});
