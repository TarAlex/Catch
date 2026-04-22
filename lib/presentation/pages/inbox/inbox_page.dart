import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drop_to_knowledge/application/controllers/share_handler_controller.dart';
import 'package:drop_to_knowledge/application/providers/inbox_providers.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';
import 'package:drop_to_knowledge/presentation/widgets/common/app_error_widget.dart';
import 'package:drop_to_knowledge/presentation/widgets/common/empty_state_widget.dart';
import 'package:drop_to_knowledge/presentation/widgets/common/vault_sync_banner.dart';
import 'package:drop_to_knowledge/presentation/widgets/inbox/filter_bar.dart';
import 'package:drop_to_knowledge/presentation/widgets/inbox/item_card.dart';

/// The inbox list screen — the app's main entry point.
///
/// Shows the [FilterBar] at the top, then a lazy [ListView] of [ItemCard]s
/// powered by [filteredInboxProvider].
///
/// Also listens to [shareHandlerControllerProvider] to surface a SnackBar
/// whenever new content arrives from the share sheet.
class InboxPage extends ConsumerStatefulWidget {
  const InboxPage({super.key});

  @override
  ConsumerState<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends ConsumerState<InboxPage> {
  @override
  void initState() {
    super.initState();
    // Listen to share-handler state changes to show feedback snackbar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listenManual(shareHandlerControllerProvider, (previous, next) {
        if (next is ShareHandlerSuccess) {
          _showSnackBar(
            '✓ "${next.item.title}" saved to inbox.',
            isError: false,
          );
        } else if (next is ShareHandlerError) {
          _showSnackBar(next.message, isError: true);
        }
      });
    });
  }

  void _showSnackBar(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredAsync = ref.watch(filteredInboxProvider);
    final query = ref.watch(searchQueryProvider);
    final typeFilter = ref.watch(typeFilterProvider);
    final isFiltered = query.isNotEmpty || typeFilter != null;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      bottomNavigationBar: const VaultSyncBanner(),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          // ── App bar ────────────────────────────────────────────────────
          SliverAppBar(
            title: const Text('Inbox'),
            floating: true,
            snap: true,
            pinned: false,
            forceElevated: innerBoxIsScrolled,
            actions: [
              // Clear all button (only shows when items exist)
              filteredAsync.maybeWhen(
                data: (items) => items.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.delete_sweep_outlined),
                        tooltip: 'Clear inbox',
                        onPressed: () => _confirmClearAll(context),
                      )
                    : const SizedBox.shrink(),
                orElse: () => const SizedBox.shrink(),
              ),
            ],
          ),

          // ── Filter bar (sticky below AppBar) ───────────────────────────
          const SliverToBoxAdapter(child: FilterBar()),
          const SliverToBoxAdapter(
            child: Divider(height: 1),
          ),
        ],

        // ── List body ───────────────────────────────────────────────────
        body: filteredAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.accent),
          ),
          error: (e, _) => AppErrorWidget(
            message: e.toString(),
            onRetry: () =>
                ref.read(inboxControllerProvider.notifier).refresh(),
          ),
          data: (items) {
            if (items.isEmpty) {
              return isFiltered
                  ? const EmptyStateWidget.noResults()
                  : const EmptyStateWidget.inbox();
            }

            return RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.backgroundElevated,
              onRefresh: () =>
                  ref.read(inboxControllerProvider.notifier).refresh(),
              child: ListView.builder(
                padding: const EdgeInsets.only(top: 8, bottom: 96),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ItemCard(
                    key: ValueKey(item.id),
                    item: item,
                    onTap: () => context.push('/inbox/${item.id}'),
                    onDelete: () => ref
                        .read(inboxControllerProvider.notifier)
                        .deleteItem(item.id),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundElevated,
        title: const Text('Clear entire inbox?'),
        content: const Text(
          'This removes all items from the inbox. Items already synced to '
          'your vault folder are not affected.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(inboxControllerProvider.notifier).clearAll();
    }
  }
}
