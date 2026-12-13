import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../recipes/domain/entities/category_entity.dart';

/// A horizontal list of categories shown as the dish picture alone, with no
/// frame or background behind it.
class CategoryStrip extends StatelessWidget {
  const CategoryStrip({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  final List<CategoryEntity> categories;
  final ValueChanged<String> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = categories[index];
          return SizedBox(
            width: 92,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => onCategoryTap(category.name),
              child: Column(
                children: [
                  SizedBox(
                    width: 95,
                    height: 85,
                    child: AppNetworkImage(
                      url: category.thumbnailUrl,
                      fit: BoxFit.contain,
                      fallbackIcon: Icons.restaurant_rounded,
                      iconSize: 36,
                      transparentBackground: true,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.inkPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
