import 'package:flutter/material.dart';
import 'package:drop_to_knowledge/core/extensions/extensions.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/presentation/widgets/inbox/item_card.dart';

/// A [ListView] that groups [InboxItem]s under sticky date-bucket headers
/// using [DateUtils.groupHeader]: "Today", "Yesterday", "This week", etc.
///
/// Accepts the same [onTap] / [onDelete] callbacks as [ItemCard].
class GroupedInboxList extends StatelessWidget {
  const GroupedInboxList({
    super.key,
    required this.items,
    required this.onTap,
    required this.onDelete,
  });

  final List<InboxItem> items;
  final void Function(InboxItem) onTap;
  final void Function(InboxItem) onDelete;

  @override
  Widget build(BuildContext context) {
    // Group items preserving original sort order (newest first).
    final grouped = items.groupBy((i) => i.groupLabel);

    // Build a flat list: [header, card, card, header, card, ...]
    final rows = <_Row>[];
    for (final entry in grouped.entries) {
      rows.add(_HeaderRow(entry.key));
      for (final item in entry.value) {
        rows.add(_ItemRow(item));
      }
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 96),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is _HeaderRow) {
          return _SectionHeader(label: row.label);
        }
        final item = (row as _ItemRow).item;
        return ItemCard(
          key: ValueKey(item.id),
          item: item,
          onTap: () => onTap(item),
          onDelete: () => onDelete(item),
        );
      },
    );
  }
}

// ── Internal data model ───────────────────────────────────────────────────────

sealed class _Row {}

class _HeaderRow extends _Row {
  _HeaderRow(this.label);
  final String label;
}

class _ItemRow extends _Row {
  _ItemRow(this.item);
  final InboxItem item;
}

// ── Section header widget ─────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textTertiary,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
