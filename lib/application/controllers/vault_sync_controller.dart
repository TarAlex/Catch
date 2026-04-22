import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drop_to_knowledge/application/providers/core_providers.dart';
import 'package:drop_to_knowledge/application/providers/inbox_providers.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/repositories/inbox_repository.dart';
import 'package:drop_to_knowledge/domain/repositories/vault_repository.dart';

// ── State ─────────────────────────────────────────────────────────────────────

/// Represents the state of a batch vault-sync operation.
sealed class VaultSyncState {
  const VaultSyncState();
}

final class VaultSyncIdle extends VaultSyncState {
  const VaultSyncIdle();
}

final class VaultSyncRunning extends VaultSyncState {
  const VaultSyncRunning({required this.total, required this.done});

  final int total;
  final int done;

  double get progress => total == 0 ? 0.0 : done / total;
}

final class VaultSyncComplete extends VaultSyncState {
  const VaultSyncComplete({
    required this.synced,
    required this.failed,
  });

  final int synced;
  final int failed;
}

final class VaultSyncError extends VaultSyncState {
  const VaultSyncError(this.message);
  final String message;
}

// ── Controller ────────────────────────────────────────────────────────────────

/// Orchestrates syncing all un-synced inbox items to the vault folder.
///
/// Designed to be triggered from the Settings screen or a long-press action.
/// Each item is written individually so a failure on one does not abort the
/// remaining items — failures are counted and reported in [VaultSyncComplete].
class VaultSyncController extends Notifier<VaultSyncState> {
  late InboxRepository _inboxRepo;
  late VaultRepository _vaultRepo;

  @override
  VaultSyncState build() {
    _inboxRepo = ref.watch(inboxRepositoryProvider);
    _vaultRepo = ref.watch(vaultRepositoryProvider);
    return const VaultSyncIdle();
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Syncs every inbox item where [InboxItem.isVaultSynced] is false.
  ///
  /// Updates state to [VaultSyncRunning] with progress, then
  /// [VaultSyncComplete] on completion or [VaultSyncError] on a fatal error.
  Future<void> syncAll() async {
    if (state is VaultSyncRunning) return; // already in progress

    List<InboxItem> pending;
    try {
      final all = await _inboxRepo.getAllItems();
      pending = all.where((i) => !i.isVaultSynced).toList();
    } catch (e) {
      state = VaultSyncError('Failed to load inbox: $e');
      return;
    }

    if (pending.isEmpty) {
      state = const VaultSyncComplete(synced: 0, failed: 0);
      return;
    }

    state = VaultSyncRunning(total: pending.length, done: 0);

    int synced = 0;
    int failed = 0;

    for (final item in pending) {
      try {
        await _vaultRepo.writeItemToVault(item);
        await _inboxRepo.updateItem(item.copyWith(isVaultSynced: true));
        synced++;
      } catch (_) {
        failed++;
      }
      state = VaultSyncRunning(total: pending.length, done: synced + failed);
    }

    // Invalidate the inbox list so the UI reflects updated sync flags.
    ref.read(inboxControllerProvider.notifier).refresh();

    state = VaultSyncComplete(synced: synced, failed: failed);
  }

  /// Syncs a single item by id. No-op if already synced.
  Future<void> syncItem(String id) async {
    final item = await _inboxRepo.getItemById(id);
    if (item == null || item.isVaultSynced) return;

    try {
      await _vaultRepo.writeItemToVault(item);
      await _inboxRepo.updateItem(item.copyWith(isVaultSynced: true));
      ref.read(inboxControllerProvider.notifier).refresh();
    } catch (e) {
      state = VaultSyncError('Failed to sync item: $e');
    }
  }

  /// Resets state back to idle (e.g. after showing a completion dialog).
  void reset() => state = const VaultSyncIdle();
}

final vaultSyncControllerProvider =
    NotifierProvider<VaultSyncController, VaultSyncState>(
  VaultSyncController.new,
);

// ── Derived providers ─────────────────────────────────────────────────────────

/// Count of items that have not yet been written to the vault.
final unsyncedCountProvider = Provider<AsyncValue<int>>((ref) {
  return ref.watch(inboxControllerProvider).whenData(
        (items) => items.where((i) => !i.isVaultSynced).length,
      );
});
