import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive_helper.dart';
import '../../../../core/widgets/centered_content.dart';
import '../../../../core/widgets/state_views.dart';
import '../cubit/shopping_cubit.dart';
import '../cubit/shopping_state.dart';
import '../widgets/add_shopping_item_dialog.dart';
import '../widgets/quick_add_field.dart';
import '../widgets/shopping_group_card.dart';
import '../widgets/shopping_progress_card.dart';

class ShoppingListPage extends StatelessWidget {
  const ShoppingListPage({super.key, required this.onExploreTap});

  final VoidCallback onExploreTap;

  Future<void> _addWithDetails(BuildContext context) async {
    final cubit = context.read<ShoppingCubit>();
    final item = await AddShoppingItemDialog.show(context);
    if (item != null) {
      await cubit.addManualItem(name: item.name, measure: item.measure);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
        actions: [
          BlocBuilder<ShoppingCubit, ShoppingState>(
            buildWhen: (previous, current) =>
                previous.purchasedCount != current.purchasedCount,
            builder: (context, state) => state.purchasedCount == 0
                ? const SizedBox.shrink()
                : TextButton.icon(
                    onPressed: context.read<ShoppingCubit>().clearPurchased,
                    icon: const Icon(Icons.done_all_rounded, size: 18),
                    label: const Text('Clear done'),
                  ),
          ),
        ],
      ),
      body: BlocBuilder<ShoppingCubit, ShoppingState>(
        builder: (context, state) {
          switch (state.status) {
            case ShoppingStatus.initial:
            case ShoppingStatus.loading:
              return const LoadingStateView(
                message: 'Loading your shopping list...',
              );
            case ShoppingStatus.error:
              return ErrorStateView(
                title: 'Shopping list unavailable',
                message: state.errorMessage ?? 'Could not load shopping list.',
                onRetry: context.read<ShoppingCubit>().loadShoppingList,
              );
            case ShoppingStatus.loaded:
              if (state.items.isEmpty) {
                return EmptyStateView(
                  title: 'Your shopping list is empty',
                  message: 'Add groceries by hand or import the ingredients of any recipe.',
                  icon: Icons.shopping_basket_outlined,
                  action: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _addWithDetails(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Item'),
                      ),
                      OutlinedButton(
                        onPressed: onExploreTap,
                        child: const Text('Browse Recipes'),
                      ),
                    ],
                  ),
                );
              }
              return _ShoppingContent(
                state: state,
                onAddWithDetails: () => _addWithDetails(context),
              );
          }
        },
      ),
    );
  }
}

class _ShoppingContent extends StatelessWidget {
  const _ShoppingContent({required this.state, required this.onAddWithDetails});

  final ShoppingState state;
  final VoidCallback onAddWithDetails;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ShoppingCubit>();
    final pad = ResponsiveHelper.horizontalPaddingForWidth(
      MediaQuery.sizeOf(context).width,
    );
    final purchased = state.purchased;

    return CenteredContent(
      maxWidth: 760,
      child: ListView(
        padding: EdgeInsets.fromLTRB(pad, 8, pad, 32),
        children: [
          ShoppingProgressCard(
            total: state.items.length,
            purchased: state.purchasedCount,
            progress: state.progress,
          ),
          const SizedBox(height: 16),
          QuickAddField(
            onSubmit: (name) => cubit.addManualItem(name: name),
            onAddWithDetails: onAddWithDetails,
          ),
          const SizedBox(height: 22),
          for (final group in state.toBuyGroups) ...[
            ShoppingGroupCard(
              title: group.title,
              icon: group.isManual
                  ? Icons.edit_note_rounded
                  : Icons.restaurant_menu_rounded,
              items: group.items,
              onToggle: (item) => cubit.toggleItemPurchased(item.id),
              onRemove: cubit.removeItem,
            ),
            const SizedBox(height: 20),
          ],
          if (purchased.isNotEmpty)
            ShoppingGroupCard(
              title: 'In your basket',
              icon: Icons.check_circle_outline_rounded,
              items: purchased,
              dimmed: true,
              onToggle: (item) => cubit.toggleItemPurchased(item.id),
              onRemove: cubit.removeItem,
            ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Tap an item to check it off · Swipe left to remove',
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: AppColors.inkSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
