import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:catch_app/application/providers/inbox_providers.dart';
import 'package:catch_app/core/theme/app_colors.dart';
import 'package:catch_app/domain/enums/item_type.dart';

/// Sticky filter bar shown below the AppBar on the inbox screen.
///
/// Contains:
/// • A search text field.
/// • A horizontally scrollable row of [ItemType] filter chips.
class FilterBar extends ConsumerStatefulWidget {
  const FilterBar({super.key});

  @override
  ConsumerState<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<FilterBar> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(
      text: ref.read(searchQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedType = ref.watch(typeFilterProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Search field ───────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (q) {
              ref.read(searchQueryProvider.notifier).setQuery(q);
              setState(() {});
            },
            style: const TextStyle(
                color: AppColors.textPrimary, fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Search inbox…',
              prefixIcon: const Icon(Icons.search_rounded,
                  color: AppColors.textTertiary, size: 20),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        setState(() {
                          _searchCtrl.clear();
                          ref.read(searchQueryProvider.notifier).setQuery('');
                        });
                      },
                      icon: const Icon(Icons.clear_rounded,
                          color: AppColors.textTertiary, size: 18),
                    )
                  : null,
            ),
          ),
        ),

        // ── Type filter chips ──────────────────────────────────────────────
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              // "All" chip
              _FilterChip(
                label: 'All',
                selected: selectedType == null,
                onTap: () =>
                    ref.read(typeFilterProvider.notifier).setFilter(null),
              ),
              // One chip per ItemType
              for (final type in ItemType.values)
                _FilterChip(
                  label: type.label,
                  selected: selectedType == type,
                  onTap: () =>
                      ref.read(typeFilterProvider.notifier).setFilter(type),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.accentContainer
                : AppColors.backgroundElevated,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.accent
                  : AppColors.surfaceBorder,
              width: selected ? 1 : 0.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? AppColors.accent
                  : AppColors.textSecondary,
              fontSize: 12,
              fontWeight:
                  selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
