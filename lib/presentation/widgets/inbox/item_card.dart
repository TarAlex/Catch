import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';
import 'package:drop_to_knowledge/presentation/widgets/common/type_badge.dart';

/// A swipeable card representing a single [InboxItem] in the inbox list.
///
/// Left-swipe reveals a red delete action.
/// Tap navigates to the item detail page.
class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  });

  final InboxItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  static final _dateFormat = DateFormat('d MMM · HH:mm');

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: _DeleteBackground(),
      confirmDismiss: (_) async => _confirmDelete(context),
      onDismissed: (_) => onDelete(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.backgroundCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: AppColors.surfaceBorder, width: 0.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Thumbnail / icon column ────────────────────────────────
              _Thumbnail(item: item),
              // ── Content column ─────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title row + badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TypeBadge(item.type, compact: true),
                        ],
                      ),

                      // Subtitle: URL domain or content preview
                      if (_subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.bodySmall,
                        ),
                      ],

                      const SizedBox(height: 8),

                      // Footer row: date + vault sync indicator + tags
                      Row(
                        children: [
                          Icon(Icons.access_time_rounded,
                              size: 11,
                              color: AppColors.textTertiary),
                          const SizedBox(width: 3),
                          Text(
                            _dateFormat.format(item.createdAt),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 11),
                          ),
                          if (item.isVaultSynced) ...[
                            const SizedBox(width: 8),
                            Icon(Icons.check_circle_outline_rounded,
                                size: 11,
                                color: AppColors.success),
                            const SizedBox(width: 3),
                            Text(
                              'Saved',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 11,
                                    color: AppColors.success,
                                  ),
                            ),
                          ],
                          const Spacer(),
                          if (item.tags.isNotEmpty)
                            Text(
                              item.tags
                                  .take(2)
                                  .map((t) => '#$t')
                                  .join(' '),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    fontSize: 11,
                                    color: AppColors.accentMuted,
                                  ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? get _subtitle {
    if (item.type == ItemType.url) return item.domain;
    if (item.content != null && item.content!.isNotEmpty) {
      return item.content!.replaceAll('\n', ' ').trim();
    }
    if (item.originalFileName != null) return item.originalFileName;
    return null;
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.backgroundElevated,
        title: const Text('Delete item?'),
        content: Text(
            'Remove "${item.title}" from your inbox? This does not affect the vault.',
            style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

// ── Thumbnail ──────────────────────────────────────────────────────────────────

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.item});

  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(12),
        bottomLeft: Radius.circular(12),
      ),
      child: SizedBox(
        width: 72,
        height: 88,
        child: _content(),
      ),
    );
  }

  Widget _content() {
    // Show image thumbnail if the item has a local image file.
    if (item.type == ItemType.image && item.localFilePath != null) {
      final file = File(item.localFilePath!);
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _IconPlaceholder(item.type),
      );
    }
    return _IconPlaceholder(item.type);
  }
}

class _IconPlaceholder extends StatelessWidget {
  const _IconPlaceholder(this.type);

  final ItemType type;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundElevated,
      child: Center(
        child: Icon(
          _icon,
          size: 28,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }

  IconData get _icon => switch (type) {
        ItemType.url => Icons.link_rounded,
        ItemType.note => Icons.notes_rounded,
        ItemType.image => Icons.image_outlined,
        ItemType.document => Icons.description_outlined,
        ItemType.audio => Icons.audio_file_outlined,
        ItemType.video => Icons.video_file_outlined,
        ItemType.unknown => Icons.help_outline_rounded,
      };
}

// ── Delete swipe background ────────────────────────────────────────────────────

class _DeleteBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.error.withAlpha(200),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_outline_rounded,
              color: Colors.white, size: 24),
          SizedBox(height: 4),
          Text('Delete',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
