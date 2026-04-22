import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drop_to_knowledge/application/controllers/vault_sync_controller.dart';
import 'package:drop_to_knowledge/application/providers/inbox_providers.dart';
import 'package:drop_to_knowledge/application/providers/vault_providers.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';

/// Settings screen.
///
/// Sections:
///  1. Vault — folder picker, current path, permission status.
///  2. About — app version.
///  3. Danger zone — clear inbox.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vaultAsync = ref.watch(vaultConfigProvider);
    final displayPath = ref.watch(vaultDisplayPathProvider);
    final isVaultReady = ref.watch(isVaultReadyProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          // ── Vault section ───────────────────────────────────────────────
          _SectionHeader('Vault folder'),
          _VaultCard(
            displayPath: displayPath,
            isReady: isVaultReady,
            isLoading: vaultAsync.isLoading,
            onChooseFolder: () async {
              await ref
                  .read(vaultConfigProvider.notifier)
                  .requestAccess();
            },
            onVerifyPermission: () async {
              await ref
                  .read(vaultConfigProvider.notifier)
                  .verifyPermission();
            },
            onForgetFolder: () async {
              final confirmed = await _confirmDialog(
                context,
                title: 'Forget vault folder?',
                body:
                    'The app will no longer sync to this folder. '
                    'Existing files in the folder are not deleted.',
                confirmLabel: 'Forget',
              );
              if (confirmed) {
                await ref
                    .read(vaultConfigProvider.notifier)
                    .clearVaultConfig();
              }
            },
          ),

          const SizedBox(height: 8),

          // ── Vault sync section ──────────────────────────────────────────
          _SectionHeader('Vault sync'),
          _VaultSyncTile(),

          const SizedBox(height: 8),

          // ── About section ───────────────────────────────────────────────
          _SectionHeader('About'),
          _InfoTile(
            icon: Icons.info_outline_rounded,
            title: 'Version',
            trailing: '1.0.0',
          ),
          _InfoTile(
            icon: Icons.storage_rounded,
            title: 'Local database',
            trailing: 'SQLite (WAL mode)',
          ),
          _InfoTile(
            icon: Icons.folder_open_rounded,
            title: 'Vault format',
            trailing: 'Markdown + YAML frontmatter',
          ),

          const SizedBox(height: 8),

          // ── Danger zone ─────────────────────────────────────────────────
          _SectionHeader('Danger zone'),
          _DangerTile(
            icon: Icons.delete_sweep_outlined,
            title: 'Clear entire inbox',
            subtitle: 'Remove all items from the database. '
                'Vault files are not affected.',
            onTap: () async {
              final confirmed = await _confirmDialog(
                context,
                title: 'Clear entire inbox?',
                body:
                    'This permanently removes all items from the local '
                    'database. Items already saved to your vault folder '
                    'are not affected.',
                confirmLabel: 'Clear inbox',
              );
              if (confirmed) {
                await ref.read(inboxControllerProvider.notifier).clearAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Inbox cleared.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDialog(
    BuildContext context, {
    required String title,
    required String body,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundElevated,
        title: Text(title),
        content: Text(body,
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

// ── Section header ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.1,
              color: AppColors.textTertiary,
            ),
      ),
    );
  }
}

// ── Vault card ────────────────────────────────────────────────────────────────

class _VaultCard extends StatelessWidget {
  const _VaultCard({
    required this.displayPath,
    required this.isReady,
    required this.isLoading,
    required this.onChooseFolder,
    required this.onVerifyPermission,
    required this.onForgetFolder,
  });

  final String displayPath;
  final bool isReady;
  final bool isLoading;
  final VoidCallback onChooseFolder;
  final VoidCallback onVerifyPermission;
  final VoidCallback onForgetFolder;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.backgroundCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status indicator row
            Row(
              children: [
                Icon(
                  isReady
                      ? Icons.check_circle_rounded
                      : Icons.folder_off_outlined,
                  color: isReady ? AppColors.success : AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  isReady ? 'Vault ready' : 'No vault configured',
                  style: TextStyle(
                    color:
                        isReady ? AppColors.success : AppColors.warning,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            // Current path
            if (isReady) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.folder_outlined,
                      size: 14, color: AppColors.textTertiary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      displayPath,
                      style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontFamily: 'monospace',
                              ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 16),

            // Action buttons
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: isLoading ? null : onChooseFolder,
                  icon: const Icon(Icons.drive_folder_upload_outlined,
                      size: 16),
                  label: Text(isReady ? 'Change folder' : 'Choose folder'),
                ),
                if (isReady) ...[
                  OutlinedButton.icon(
                    onPressed: isLoading ? null : onVerifyPermission,
                    icon: const Icon(Icons.verified_outlined, size: 16),
                    label: const Text('Verify permission'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(
                          color: AppColors.error, width: 0.5),
                    ),
                    onPressed: isLoading ? null : onForgetFolder,
                    icon: const Icon(Icons.link_off_rounded, size: 16),
                    label: const Text('Forget folder'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Info tile ─────────────────────────────────────────────────────────────────

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary, size: 20),
      title: Text(title),
      trailing: Text(
        trailing,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: AppColors.textTertiary),
      ),
      dense: true,
    );
  }
}

// ── Vault sync tile ───────────────────────────────────────────────────────────

class _VaultSyncTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncState = ref.watch(vaultSyncControllerProvider);
    final unsyncedAsync = ref.watch(unsyncedCountProvider);
    final isReady = ref.watch(isVaultReadyProvider);

    final unsyncedCount = unsyncedAsync.valueOrNull ?? 0;
    final isRunning = syncState is VaultSyncRunning;

    String subtitle;
    if (!isReady) {
      subtitle = 'Choose a vault folder first.';
    } else if (isRunning) {
      subtitle =
          'Syncing ${syncState.done} / ${syncState.total}…';
    } else if (syncState is VaultSyncComplete) {
      subtitle =
          '${syncState.synced} synced · ${syncState.failed} failed.';
    } else {
      subtitle = unsyncedCount == 0
          ? 'All items synced to vault.'
          : '$unsyncedCount item${unsyncedCount == 1 ? '' : 's'} pending sync.';
    }

    return ListTile(
      leading: isRunning
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                value: syncState.progress,
                strokeWidth: 2,
                color: AppColors.accent,
              ),
            )
          : Icon(
              unsyncedCount == 0 && isReady
                  ? Icons.check_circle_outline_rounded
                  : Icons.sync_rounded,
              color: unsyncedCount == 0 && isReady
                  ? AppColors.success
                  : AppColors.textSecondary,
              size: 20,
            ),
      title: const Text('Sync all to vault'),
      subtitle: Text(
        subtitle,
        style: Theme.of(context)
            .textTheme
            .bodySmall
            ?.copyWith(color: AppColors.textTertiary),
      ),
      trailing: isReady && !isRunning && unsyncedCount > 0
          ? FilledButton(
              onPressed: () =>
                  ref.read(vaultSyncControllerProvider.notifier).syncAll(),
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: const Size(0, 36),
              ),
              child: const Text('Sync now', style: TextStyle(fontSize: 13)),
            )
          : null,
      dense: true,
    );
  }
}


class _DangerTile extends StatelessWidget {
  const _DangerTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.error, size: 20),
      title: Text(title,
          style: const TextStyle(color: AppColors.error)),
      subtitle: Text(subtitle,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: AppColors.textTertiary)),
      onTap: onTap,
    );
  }
}
