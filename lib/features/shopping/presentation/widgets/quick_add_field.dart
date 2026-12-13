import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// A one-line field to add an item quickly; the tune button opens the full
/// dialog where a quantity can be entered too.
class QuickAddField extends StatefulWidget {
  const QuickAddField({
    super.key,
    required this.onSubmit,
    required this.onAddWithDetails,
  });

  final ValueChanged<String> onSubmit;
  final VoidCallback onAddWithDetails;

  @override
  State<QuickAddField> createState() => _QuickAddFieldState();
}

class _QuickAddFieldState extends State<QuickAddField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    widget.onSubmit(name);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      onSubmitted: (_) => _submit(),
      decoration: InputDecoration(
        hintText: 'Add an item (e.g. Olive oil)',
        prefixIcon: const Icon(Icons.add_rounded, color: AppColors.sagePrimary),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Add with quantity',
              onPressed: widget.onAddWithDetails,
              icon: const Icon(Icons.tune_rounded),
            ),
            IconButton(
              tooltip: 'Add',
              onPressed: _submit,
              icon: const Icon(
                Icons.arrow_upward_rounded,
                color: AppColors.sagePrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
