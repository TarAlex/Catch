import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:drop_to_knowledge/application/providers/inbox_providers.dart';
import 'package:drop_to_knowledge/application/providers/vault_providers.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/presentation/widgets/common/app_error_widget.dart';
import 'package:drop_to_knowledge/presentation/widgets/common/type_badge.dart';
import 'package:drop_to_knowledge/presentation/widgets/item_detail/media_preview_widget.dart';
import 'package:drop_to_knowledge/presentation/widgets/item_detail/tag_editor.dart';

/// Full-screen detail view for a single [InboxItem].
///
/// Features:
///  • Type-aware media preview via [MediaPreviewWidget].
///  • Inline tag editing via [TagEditor].
///  • Comment text field (saved on focus-lost or explicit save tap).
///  • "Save to Vault" action in the AppBar.
///  • "Open" button for URLs and binary files.
class ItemDetailPage extends ConsumerStatefulWidget {
  const ItemDetailPage({super.key, required this.itemId});

  final String itemId;

  @override
  ConsumerState<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends ConsumerState<ItemDetailPage> {
  late final TextEditingController _commentCtrl;
  bool _isSaving = false;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _commentCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  // ── Derived item from inbox list ─────────────────────────────────────────

  InboxItem? _itemFrom(List<InboxItem> items) =>
      items.where((i) => i.id == widget.itemId).firstOrNull;

  // ── Actions ───────────────────────────────────────────────────────────────

  Future<void> _saveComment(InboxItem item) async {
    final comment = _commentCtrl.text.trim();
    if (comment == item.comment) return;
    setState(() => _isSaving = true);
    await ref
        .read(inboxControllerProvider.notifier)
        .updateItem(item.copyWith(comment: comment.isEmpty ? null : comment));
    setState(() => _isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Comment saved.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _updateTags(InboxItem item, List<String> tags) async {
    await ref
        .read(inboxControllerProvider.notifier)
        .updateItem(item.copyWith(tags: tags));
  }

  Future<void> _syncToVault(InboxItem item) async {
    setState(() => _isSyncing = true);
    try {
      final path = await ref
          .read(vaultConfigProvider.notifier)
          .syncItemToVault(item);
      await ref
          .read(inboxControllerProvider.notifier)
          .updateItem(item.copyWith(isVaultSynced: true));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved to vault: $path'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Vault sync failed: $e'),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      setState(() => _isSyncing = false);
    }
  }

  Future<void> _openItem(InboxItem item) async {
    if (item.url != null) {
      final uri = Uri.tryParse(item.url!);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
  }

  Future<void> _copyUrl(InboxItem item) async {
    if (item.url == null) return;
    await Clipboard.setData(ClipboardData(text: item.url!));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('URL copied to clipboard.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final inboxAsync = ref.watch(inboxControllerProvider);
    final isVaultReady = ref.watch(isVaultReadyProvider);

    return inboxAsync.when(
      loading: () => const Scaffold(
        body: Center(
            child: CircularProgressIndicator(color: AppColors.accent)),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: AppErrorWidget(message: e.toString()),
      ),
      data: (items) {
        final item = _itemFrom(items);
        if (item == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Item not found.')),
          );
        }

        // Sync comment controller on first render.
        if (_commentCtrl.text.isEmpty && item.comment != null) {
          _commentCtrl.text = item.comment!;
        }

        return Scaffold(
          backgroundColor: AppColors.backgroundPrimary,
          appBar: AppBar(
            title: TypeBadge(item.type),
            centerTitle: false,
            actions: [
              // Copy URL button (only for links)
              if (item.hasUrl)
                IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  tooltip: 'Copy URL',
                  onPressed: () => _copyUrl(item),
                ),
              // Open in external app
              if (item.hasUrl || item.hasFile)
                IconButton(
                  icon: const Icon(Icons.open_in_new_rounded),
                  tooltip: 'Open',
                  onPressed: () => _openItem(item),
                ),
              // Save to vault
              if (!item.isVaultSynced && isVaultReady)
                _isSyncing
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: AppColors.accent),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.save_alt_rounded),
                        tooltip: 'Save to vault',
                        onPressed: () => _syncToVault(item),
                      ),
              if (item.isVaultSynced)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.check_circle_rounded,
                      color: AppColors.success),
                ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title ──────────────────────────────────────────────
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),

                // ── Meta row ───────────────────────────────────────────
                _MetaRow(item: item),
                const SizedBox(height: 20),

                // ── Media preview ──────────────────────────────────────
                MediaPreviewWidget(item: item),
                const SizedBox(height: 24),

                // ── Tags ───────────────────────────────────────────────
                _SectionLabel('Tags'),
                const SizedBox(height: 8),
                TagEditor(
                  tags: item.tags,
                  onChanged: (tags) => _updateTags(item, tags),
                ),
                const SizedBox(height: 24),

                // ── Comment ────────────────────────────────────────────
                _SectionLabel('Comment'),
                const SizedBox(height: 8),
                TextField(
                  controller: _commentCtrl,
                  maxLines: 4,
                  onTapOutside: (_) => _saveComment(item),
                  decoration: const InputDecoration(
                    hintText: 'Add a note about this item…',
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonal(
                    onPressed: _isSaving ? null : () => _saveComment(item),
                    child: _isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save comment'),
                  ),
                ),
                const SizedBox(height: 24),

                // ── Metadata table ─────────────────────────────────────
                if (item.metadata.isNotEmpty) ...[
                  _SectionLabel('Metadata'),
                  const SizedBox(height: 8),
                  _MetadataTable(item.metadata),
                ],

                // ── Vault status ───────────────────────────────────────
                if (!isVaultReady && !item.isVaultSynced) ...[
                  const SizedBox(height: 16),
                  _VaultNotReadyBanner(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.textTertiary,
            letterSpacing: 0.8,
          ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.item});
  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    final ts = Theme.of(context).textTheme.bodySmall;
    return Wrap(
      spacing: 12,
      children: [
        Text(
          _formatDate(item.createdAt),
          style: ts,
        ),
        if (item.domain.isNotEmpty)
          Text(item.domain, style: ts?.copyWith(color: AppColors.typeUrl)),
        if (item.fileSizeBytes != null)
          Text(
            _formatSize(item.fileSizeBytes!),
            style: ts,
          ),
      ],
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day} ${_monthName(dt.month)} ${dt.year} · '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _monthName(int m) => const [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m];

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1048576) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / 1048576).toStringAsFixed(1)} MB';
  }
}

class _MetadataTable extends StatelessWidget {
  const _MetadataTable(this.metadata);
  final Map<String, dynamic> metadata;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Column(
        children: metadata.entries.map((e) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 100,
                  child: Text(
                    e.key,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: Text(
                    e.value.toString(),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _VaultNotReadyBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withAlpha(24),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: AppColors.warning.withAlpha(76), width: 0.5),
      ),
      child: Row(
        children: [
          const Icon(Icons.folder_off_outlined,
              color: AppColors.warning, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'No vault folder configured. Go to Settings to select one.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.warning,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
