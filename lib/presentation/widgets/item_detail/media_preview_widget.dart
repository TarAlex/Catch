import 'dart:io';
import 'package:flutter/material.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';
import 'package:drop_to_knowledge/core/utils/file_utils.dart';
import 'package:drop_to_knowledge/domain/entities/inbox_item.dart';
import 'package:drop_to_knowledge/domain/enums/item_type.dart';

/// Renders a type-appropriate media preview for an [InboxItem].
///
/// • Image → full-width photo with pinch-to-zoom via [InteractiveViewer].
/// • Audio/Video → metadata card with file info (no in-app player; opens externally).
/// • Document/PDF → icon card with file name and size.
/// • Note → formatted text block.
/// • URL → styled link card.
class MediaPreviewWidget extends StatelessWidget {
  const MediaPreviewWidget({super.key, required this.item});

  final InboxItem item;

  @override
  Widget build(BuildContext context) => switch (item.type) {
        ItemType.image => _ImagePreview(item),
        ItemType.audio || ItemType.video => _MediaFileCard(item),
        ItemType.document => _DocumentCard(item),
        ItemType.url => _UrlCard(item),
        ItemType.note => _NotePreview(item),
        ItemType.unknown => _UnknownCard(item),
      };
}

// ── Image ─────────────────────────────────────────────────────────────────────

class _ImagePreview extends StatelessWidget {
  const _ImagePreview(this.item);
  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    if (item.localFilePath == null) return const _FallbackIcon(Icons.image_not_supported_outlined);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: InteractiveViewer(
        clipBehavior: Clip.none,
        child: Image.file(
          File(item.localFilePath!),
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              const _FallbackIcon(Icons.broken_image_outlined),
        ),
      ),
    );
  }
}

// ── Audio / Video ─────────────────────────────────────────────────────────────

class _MediaFileCard extends StatelessWidget {
  const _MediaFileCard(this.item);
  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    final isAudio = item.type == ItemType.audio;
    return _InfoCard(
      icon: isAudio ? Icons.audio_file_outlined : Icons.video_file_outlined,
      iconColor: isAudio ? AppColors.typeAudio : AppColors.typeVideo,
      title: item.originalFileName ?? item.title,
      rows: [
        if (item.mimeType != null) ('Type', item.mimeType!),
        if (item.fileSizeBytes != null)
          ('Size', FileUtils.formatBytes(item.fileSizeBytes!)),
        if (item.metadata['duration_ms'] != null)
          ('Duration', _formatDuration(item.metadata['duration_ms'] as int)),
      ],
      footnote: 'Tap "Open" to play in your device media app.',
    );
  }

  String _formatDuration(int ms) {
    final d = Duration(milliseconds: ms);
    final mm = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final ss = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${d.inHours > 0 ? '${d.inHours}:' : ''}$mm:$ss';
  }
}

// ── Document / PDF ────────────────────────────────────────────────────────────

class _DocumentCard extends StatelessWidget {
  const _DocumentCard(this.item);
  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      icon: Icons.description_outlined,
      iconColor: AppColors.typeDocument,
      title: item.originalFileName ?? item.title,
      rows: [
        if (item.mimeType != null) ('Type', item.mimeType!),
        if (item.fileSizeBytes != null)
          ('Size', FileUtils.formatBytes(item.fileSizeBytes!)),
      ],
      footnote: 'Tap "Open" to view in a compatible app.',
    );
  }
}

// ── URL card ──────────────────────────────────────────────────────────────────

class _UrlCard extends StatelessWidget {
  const _UrlCard(this.item);
  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.typeUrl.withAlpha(28),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.link_rounded,
                color: AppColors.typeUrl, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.domain.isNotEmpty ? item.domain : item.title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.url != null)
                  Text(
                    item.url!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.typeUrl,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Note ──────────────────────────────────────────────────────────────────────

class _NotePreview extends StatelessWidget {
  const _NotePreview(this.item);
  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Text(
        item.content ?? 'No content',
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(height: 1.6),
      ),
    );
  }
}

// ── Unknown ───────────────────────────────────────────────────────────────────

class _UnknownCard extends StatelessWidget {
  const _UnknownCard(this.item);
  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      icon: Icons.help_outline_rounded,
      iconColor: AppColors.typeUnknown,
      title: item.originalFileName ?? item.title,
      rows: [
        if (item.mimeType != null) ('Type', item.mimeType!),
        if (item.fileSizeBytes != null)
          ('Size', FileUtils.formatBytes(item.fileSizeBytes!)),
      ],
    );
  }
}

// ── Shared sub-widgets ────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.rows = const [],
    this.footnote,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final List<(String, String)> rows;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(28),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (rows.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 4),
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        value,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppColors.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (footnote != null) ...[
            const SizedBox(height: 12),
            Text(
              footnote!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.backgroundElevated,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
          child: Icon(icon, size: 48, color: AppColors.textTertiary)),
    );
  }
}
