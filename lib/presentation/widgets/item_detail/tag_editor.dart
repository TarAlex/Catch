import 'package:flutter/material.dart';
import 'package:drop_to_knowledge/core/theme/app_colors.dart';

/// An inline chip-based tag editor.
///
/// Displays existing [tags] as removable chips and shows an
/// "Add tag" text field that appends on submit.
class TagEditor extends StatefulWidget {
  const TagEditor({
    super.key,
    required this.tags,
    required this.onChanged,
    this.enabled = true,
  });

  final List<String> tags;
  final ValueChanged<List<String>> onChanged;
  final bool enabled;

  @override
  State<TagEditor> createState() => _TagEditorState();
}

class _TagEditorState extends State<TagEditor> {
  late final TextEditingController _ctrl;
  late List<String> _tags;

  @override
  void initState() {
    super.initState();
    _tags = List.from(widget.tags);
    _ctrl = TextEditingController();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _addTag(String raw) {
    final tag = raw.trim().toLowerCase().replaceAll(' ', '-');
    if (tag.isEmpty || _tags.contains(tag)) {
      _ctrl.clear();
      return;
    }
    setState(() => _tags.add(tag));
    widget.onChanged(List.unmodifiable(_tags));
    _ctrl.clear();
  }

  void _removeTag(String tag) {
    setState(() => _tags.remove(tag));
    widget.onChanged(List.unmodifiable(_tags));
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Existing tag chips
        for (final tag in _tags)
          InputChip(
            label: Text('#$tag'),
            onDeleted: widget.enabled ? () => _removeTag(tag) : null,
            backgroundColor: AppColors.accentContainer,
            labelStyle: const TextStyle(
                color: AppColors.accent,
                fontSize: 12,
                fontWeight: FontWeight.w500),
            deleteIconColor: AppColors.accent,
            side: const BorderSide(color: AppColors.accent, width: 0.5),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),

        // Add-tag input field
        if (widget.enabled)
          SizedBox(
            width: 120,
            height: 34,
            child: TextField(
              controller: _ctrl,
              onSubmitted: _addTag,
              textInputAction: TextInputAction.done,
              style: const TextStyle(
                  color: AppColors.textPrimary, fontSize: 12),
              decoration: InputDecoration(
                hintText: '+ Add tag',
                hintStyle: const TextStyle(
                    color: AppColors.textTertiary, fontSize: 12),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                      color: AppColors.surfaceBorder, width: 0.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                      color: AppColors.surfaceBorder, width: 0.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(
                      color: AppColors.accent, width: 1),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
