import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/shopping_item.dart';

/// A titled card holding a list of shopping items. Items can be checked off
/// with a tap and removed by swiping them away.
class ShoppingGroupCard extends StatelessWidget {
  const ShoppingGroupCard({
    super.key,
    required this.title,
    required this.items,
    required this.onToggle,
    required this.onRemove,
    this.icon = Icons.restaurant_menu_rounded,
    this.dimmed = false,
  });

  final String title;
  final IconData icon;
  final List<ShoppingItem> items;

  /// Purchased items are drawn faded with a strike-through.
  final bool dimmed;
  final ValueChanged<ShoppingItem> onToggle;
  final ValueChanged<ShoppingItem> onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Row(
            children: [
              Icon(icon, size: 18, color: AppColors.terracottaAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.sageLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${items.length}',
                  style: const TextStyle(
                    color: AppColors.sagePrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    indent: 56,
                    color: AppColors.borderSubtle,
                  ),
                _ItemRow(
                  item: items[i],
                  dimmed: dimmed,
                  onToggle: () => onToggle(items[i]),
                  onRemove: () => onRemove(items[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.dimmed,
    required this.onToggle,
    required this.onRemove,
  });

  final ShoppingItem item;
  final bool dimmed;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final measure = item.measure;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        color: AppColors.errorColor,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      child: Material(
        color: AppColors.warmSurface,
        child: InkWell(
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                _CheckCircle(checked: item.isPurchased),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    item.name,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      decoration: dimmed ? TextDecoration.lineThrough : null,
                      color: dimmed
                          ? AppColors.inkSecondary
                          : AppColors.inkPrimary,
                    ),
                  ),
                ),
                if (measure != null && measure.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softSand,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      measure,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: AppColors.inkPrimary),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckCircle extends StatelessWidget {
  const _CheckCircle({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: checked ? AppColors.sagePrimary : Colors.transparent,
        border: Border.all(
          color: checked ? AppColors.sagePrimary : AppColors.borderSubtle,
          width: 2,
        ),
      ),
      child: checked
          ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
          : null,
    );
  }
}
