import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/category_entity.dart';

/// Two rows of choice chips: categories and cuisines (areas).
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.categories,
    required this.areas,
    required this.selectedCategory,
    required this.selectedArea,
    required this.onCategorySelected,
    required this.onAreaSelected,
  });

  final List<CategoryEntity> categories;
  final List<String> areas;
  final String? selectedCategory;
  final String? selectedArea;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<String> onAreaSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (categories.isNotEmpty) ...[
          _ChipRow(
            labels: [for (final category in categories) category.name],
            selected: selectedCategory,
            onSelected: onCategorySelected,
          ),
          const SizedBox(height: 10),
        ],
        if (areas.isNotEmpty)
          Row(
            children: [
              const Icon(
                Icons.public_rounded,
                size: 18,
                color: AppColors.terracottaAccent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ChipRow(
                  labels: areas,
                  selected: selectedArea,
                  selectedColor: AppColors.terracottaAccent,
                  onSelected: onAreaSelected,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({
    required this.labels,
    required this.selected,
    required this.onSelected,
    this.selectedColor,
  });

  final List<String> labels;
  final String? selected;
  final ValueChanged<String> onSelected;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = labels[index];
          final isSelected = selected == label;
          return ChoiceChip(
            label: Text(label),
            selected: isSelected,
            selectedColor: selectedColor,
            labelStyle: isSelected
                ? const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  )
                : null,
            checkmarkColor: Colors.white,
            onSelected: (_) => onSelected(label),
          );
        },
      ),
    );
  }
}
