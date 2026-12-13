import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/ingredient_item.dart';

class IngredientsSection extends StatelessWidget {
  const IngredientsSection({
    super.key,
    required this.ingredients,
    required this.onAddAllToShoppingList,
  });

  final List<IngredientItem> ingredients;
  final VoidCallback onAddAllToShoppingList;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Ingredients (${ingredients.length})',
                style: textTheme.titleLarge,
              ),
            ),
            if (ingredients.isNotEmpty)
              TextButton.icon(
                onPressed: onAddAllToShoppingList,
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                label: const Text('Add to List'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.terracottaAccent,
                  textStyle: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (ingredients.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.softSand,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'No ingredient list was provided for this meal.',
              style: textTheme.bodyMedium,
            ),
          )
        else
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < ingredients.length; i++) ...[
                  if (i > 0)
                    const Divider(
                      height: 1,
                      indent: 16,
                      endIndent: 16,
                      color: AppColors.borderSubtle,
                    ),
                  _IngredientRow(item: ingredients[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.item});

  final IngredientItem item;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.sagePrimary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item.name,
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
          if (item.measure.isNotEmpty) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.softSand,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                item.measure,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.inkPrimary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
