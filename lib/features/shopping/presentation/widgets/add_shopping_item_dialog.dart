import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

typedef NewShoppingItem = ({String name, String? measure});

/// Asks for an item name and an optional quantity. Pops with a
/// [NewShoppingItem], or null when cancelled.
class AddShoppingItemDialog extends StatefulWidget {
  const AddShoppingItemDialog({super.key});

  static Future<NewShoppingItem?> show(BuildContext context) =>
      showDialog<NewShoppingItem>(
        context: context,
        builder: (_) => const AddShoppingItemDialog(),
      );

  @override
  State<AddShoppingItemDialog> createState() => _AddShoppingItemDialogState();
}

class _AddShoppingItemDialogState extends State<AddShoppingItemDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _measureController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _measureController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final measure = _measureController.text.trim();
    Navigator.of(context).pop((
      name: _nameController.text.trim(),
      measure: measure.isEmpty ? null : measure,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.warmSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Add Grocery Item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ingredient Name',
                hintText: 'e.g., Olive Oil, Garlic',
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Please enter an ingredient name'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _measureController,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.sentences,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Quantity / Measure (Optional)',
                hintText: 'e.g., 2 tbsp, 500g',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _submit, child: const Text('Add')),
      ],
    );
  }
}
