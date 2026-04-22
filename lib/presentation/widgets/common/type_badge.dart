import 'package:flutter/material.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

/// A small pill badge displaying the human-readable [ItemType] label.
///
/// Used in [ItemCard] and the detail page header.
class TypeBadge extends StatelessWidget {
  const TypeBadge(this.type, {super.key, this.compact = false});

  final ItemType type;

  /// When `true`, uses a smaller font and tighter padding (for dense lists).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(type);
    return Container(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
          : const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(76), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _iconFor(type),
            size: compact ? 10 : 12,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            type.label,
            style: TextStyle(
              color: color,
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  static Color _colorFor(ItemType type) => switch (type) {
        ItemType.url => AppColors.typeUrl,
        ItemType.note => AppColors.typeNote,
        ItemType.image => AppColors.typeImage,
        ItemType.document => AppColors.typeDocument,
        ItemType.audio => AppColors.typeAudio,
        ItemType.video => AppColors.typeVideo,
        ItemType.unknown => AppColors.typeUnknown,
      };

  static IconData _iconFor(ItemType type) => switch (type) {
        ItemType.url => Icons.link_rounded,
        ItemType.note => Icons.notes_rounded,
        ItemType.image => Icons.image_outlined,
        ItemType.document => Icons.description_outlined,
        ItemType.audio => Icons.audio_file_outlined,
        ItemType.video => Icons.video_file_outlined,
        ItemType.unknown => Icons.help_outline_rounded,
      };
}
