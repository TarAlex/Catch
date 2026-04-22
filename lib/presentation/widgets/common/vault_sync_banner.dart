import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drop_to_knowledge/application/controllers/vault_sync_controller.dart';
import 'package:drop_to_knowledge/application/providers/vault_providers.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';

/// A non-intrusive bottom banner shown when:
///   1. The vault is ready (`isVaultReady == true`), AND
///   2. There are one or more unsynced items in the inbox.
///
/// Shows a "Sync now" button that triggers [VaultSyncController.syncAll].
/// Disappears automatically when all items are synced.
class VaultSyncBanner extends ConsumerWidget {
  const VaultSyncBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isReady = ref.watch(isVaultReadyProvider);
    final unsyncedAsync = ref.watch(unsyncedCountProvider);
    final syncState = ref.watch(vaultSyncControllerProvider);

    if (!isReady) return const SizedBox.shrink();

    return unsyncedAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (count) {
        if (count == 0 && syncState is! VaultSyncRunning) {
          return const SizedBox.shrink();
        }

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: AppColors.backgroundElevated,
            border: const Border(
              top: BorderSide(color: AppColors.surfaceBorder, width: 0.5),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                // Progress / icon
                if (syncState is VaultSyncRunning)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      value: syncState.progress,
                      strokeWidth: 2,
                      color: AppColors.accent,
                      backgroundColor: AppColors.accentMuted,
                    ),
                  )
                else
                  const Icon(
                    Icons.cloud_upload_outlined,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),

                const SizedBox(width: 10),

                // Label
                Expanded(
                  child: Text(
                    syncState is VaultSyncRunning
                        ? 'Syncing ${syncState.done} / ${syncState.total}…'
                        : '$count item${count == 1 ? '' : 's'} not yet saved to vault.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),

                // Action button
                if (syncState is! VaultSyncRunning)
                  TextButton(
                    onPressed: () => ref
                        .read(vaultSyncControllerProvider.notifier)
                        .syncAll(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Sync now',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
