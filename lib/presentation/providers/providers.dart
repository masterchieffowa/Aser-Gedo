import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/repositories.dart';
import '../../domain/models/models.dart';

// Repository providers
final categoryRepositoryProvider = Provider((ref) => CategoryRepository());
final addonRepositoryProvider = Provider((ref) => AddOnRepository());
final productRepositoryProvider = Provider((ref) => ProductRepository());
final orderRepositoryProvider = Provider((ref) => OrderRepository());

// Categories provider
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repo = ref.watch(categoryRepositoryProvider);
  return await repo.getAll();
});

// AddOns provider
final addonsProvider = FutureProvider<List<AddOn>>((ref) async {
  final repo = ref.watch(addonRepositoryProvider);
  return await repo.getAll();
});

// Products provider
final productsProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  return await repo.getAll();
});

// Selected category provider
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// Filtered products provider
final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final products = ref.watch(productsProvider);

  return products.whenData((productList) {
    if (selectedCategory == null) {
      return productList;
    }
    return productList.where((p) => p.categoryId == selectedCategory).toList();
  });
});

// Cart provider
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(CartItem newItem) {
    // Check if item with same product, size, and addons exists
    final existingIndex = state.indexWhere((item) =>
        item.product.id == newItem.product.id &&
        item.size == newItem.size &&
        _areAddonListsEqual(item.selectedAddons, newItem.selectedAddons));

    if (existingIndex >= 0) {
      // Update quantity of existing item
      final updatedItem = state[existingIndex].copyWith(
        quantity: state[existingIndex].quantity + newItem.quantity,
      );
      state = [
        ...state.sublist(0, existingIndex),
        updatedItem,
        ...state.sublist(existingIndex + 1),
      ];
    } else {
      // Add new item
      state = [...state, newItem];
    }
  }

  bool _areAddonListsEqual(List<AddOn> list1, List<AddOn> list2) {
    if (list1.length != list2.length) return false;
    final ids1 = list1.map((a) => a.id).toSet();
    final ids2 = list2.map((a) => a.id).toSet();
    return ids1.difference(ids2).isEmpty;
  }

  void removeItem(String itemId) {
    state = state.where((item) => item.id != itemId).toList();
  }

  void updateQuantity(String itemId, int quantity) {
    if (quantity <= 0) {
      removeItem(itemId);
      return;
    }

    final index = state.indexWhere((item) => item.id == itemId);
    if (index >= 0) {
      final updatedItem = state[index].copyWith(quantity: quantity);
      state = [
        ...state.sublist(0, index),
        updatedItem,
        ...state.sublist(index + 1),
      ];
    }
  }

  void clear() {
    state = [];
  }

  double get total {
    return state.fold(0, (sum, item) => sum + item.totalPrice);
  }
}

// Cart total provider
final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.totalPrice);
});

// Cart item count provider
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.fold(0, (sum, item) => sum + item.quantity);
});

// Daily report provider
final dailyReportProvider =
    FutureProvider.family<Map<String, dynamic>, DateTime>((ref, date) async {
  final repo = ref.watch(orderRepositoryProvider);
  return await repo.getDailySummary(date);
});

// Orders provider
final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final repo = ref.watch(orderRepositoryProvider);
  return await repo.getAll();
});
