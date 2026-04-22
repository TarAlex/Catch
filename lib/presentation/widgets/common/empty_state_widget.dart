import 'package:flutter/material.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';

/// Centered empty-state illustration + message.
///
/// Used when the inbox has no items or a search returns no results.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  /// Convenience constructor for an empty inbox.
  const EmptyStateWidget.inbox({super.key})
      : icon = Icons.inbox_outlined,
        title = 'Your inbox is empty',
        subtitle = 'Share links, files or text from any app to get started.',
        action = null;

  /// Convenience constructor for no search results.
  const EmptyStateWidget.noResults({super.key})
      : icon = Icons.search_off_rounded,
        title = 'No results',
        subtitle = 'Try a different keyword or clear the filter.',
        action = null;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.accentContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: AppColors.accent),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 28),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
