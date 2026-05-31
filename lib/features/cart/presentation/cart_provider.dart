import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../cart/domain/cart_item_model.dart';
import '../../restaurant/domain/menu_item_model.dart';

class CartProvider extends ChangeNotifier {
  final Uuid _uuid;
  final List<CartItemModel> _items = [];
  String? _restaurantId;
  String? _restaurantName;

  CartProvider({required Uuid uuid}) : _uuid = uuid;

  List<CartItemModel> get items => List.unmodifiable(_items);
  String? get restaurantId => _restaurantId;
  String? get restaurantName => _restaurantName;
  bool get isEmpty => _items.isEmpty;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  bool isFromDifferentRestaurant(String restaurantId) =>
      _restaurantId != null && _restaurantId != restaurantId;

  int getQuantityForItem(String menuItemId) {
    final index = _items.indexWhere((i) => i.menuItemId == menuItemId);
    return index == -1 ? 0 : _items[index].quantity;
  }

  void addItem({
    required MenuItemModel item,
    required String restaurantId,
    required String restaurantName,
    required int quantity,
    Map<String, String> selectedOptions = const {},
    double optionsExtraPrice = 0.0,
  }) {
    _restaurantId = restaurantId;
    _restaurantName = restaurantName;

    final existingIndex = _items.indexWhere(
      (i) =>
          i.menuItemId == item.id &&
          _mapsEqual(i.selectedOptions, selectedOptions),
    );

    if (existingIndex != -1) {
      final existing = _items[existingIndex];
      _items[existingIndex] =
          existing.copyWithQuantity(existing.quantity + quantity);
    } else {
      _items.add(CartItemModel.fromMenuItem(
        cartItemId: _uuid.v4(),
        item: item,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        quantity: quantity,
        selectedOptions: selectedOptions,
        optionsExtraPrice: optionsExtraPrice,
      ));
    }
    notifyListeners();
  }

  void updateQuantity(String cartItemId, int newQuantity) {
    if (newQuantity <= 0) {
      removeItem(cartItemId);
      return;
    }
    final index = _items.indexWhere((i) => i.id == cartItemId);
    if (index != -1) {
      _items[index] = _items[index].copyWithQuantity(newQuantity);
      notifyListeners();
    }
  }

  void removeItem(String cartItemId) {
    _items.removeWhere((i) => i.id == cartItemId);
    if (_items.isEmpty) {
      _restaurantId = null;
      _restaurantName = null;
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _restaurantId = null;
    _restaurantName = null;
    notifyListeners();
  }

  bool _mapsEqual(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (a[key] != b[key]) return false;
    }
    return true;
  }
}

