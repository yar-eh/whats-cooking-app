import 'package:equatable/equatable.dart';

import '../../../../core/presentation/ui_message.dart';
import '../../domain/entities/shopping_item.dart';

enum ShoppingStatus { initial, loading, loaded, error }

/// Items still to buy that came from the same recipe (or were added by hand).
class ShoppingGroup {
  const ShoppingGroup({
    required this.title,
    required this.items,
    required this.isManual,
  });

  final String title;
  final List<ShoppingItem> items;
  final bool isManual;
}

class ShoppingState extends Equatable {
  const ShoppingState({
    this.status = ShoppingStatus.initial,
    this.items = const [],
    this.errorMessage,
    this.feedback,
  });

  final ShoppingStatus status;
  final List<ShoppingItem> items;
  final String? errorMessage;

  /// One-shot message for a snackbar.
  final UiMessage? feedback;

  List<ShoppingItem> get toBuy =>
      items.where((item) => !item.isPurchased).toList();
  List<ShoppingItem> get purchased =>
      items.where((item) => item.isPurchased).toList();

  /// Items to buy, grouped by recipe. Hand-added items form the last group.
  List<ShoppingGroup> get toBuyGroups {
    final byRecipe = <String, List<ShoppingItem>>{};
    final manual = <ShoppingItem>[];
    for (final item in toBuy) {
      final recipe = item.sourceRecipe;
      if (recipe == null || recipe.isEmpty) {
        manual.add(item);
      } else {
        byRecipe.putIfAbsent(recipe, () => []).add(item);
      }
    }
    return [
      for (final entry in byRecipe.entries)
        ShoppingGroup(title: entry.key, items: entry.value, isManual: false),
      if (manual.isNotEmpty)
        ShoppingGroup(title: 'Added by you', items: manual, isManual: true),
    ];
  }

  /// Share of items already bought, from 0 to 1.
  double get progress => items.isEmpty ? 0 : purchasedCount / items.length;

  int get unpurchasedCount => toBuy.length;
  int get purchasedCount => purchased.length;

  ShoppingState copyWith({
    ShoppingStatus? status,
    List<ShoppingItem>? items,
    String? errorMessage,
    UiMessage? feedback,
  }) => ShoppingState(
    status: status ?? this.status,
    items: items ?? this.items,
    errorMessage: errorMessage ?? this.errorMessage,
    feedback: feedback ?? this.feedback,
  );

  @override
  List<Object?> get props => [status, items, errorMessage, feedback];
}
