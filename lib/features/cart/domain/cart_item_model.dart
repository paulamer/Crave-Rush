import 'package:equatable/equatable.dart';
import '../../restaurant/domain/menu_item_model.dart';

class CartItemModel extends Equatable {
  final String id;
  final String menuItemId;
  final String restaurantId;
  final String restaurantName;
  final String name;
  final double unitPrice;
  final int quantity;
  final String imageUrl;
  final Map<String, String> selectedOptions;
  final double optionsExtraPrice;

  const CartItemModel({
    required this.id,
    required this.menuItemId,
    required this.restaurantId,
    required this.restaurantName,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.imageUrl,
    this.selectedOptions = const {},
    this.optionsExtraPrice = 0.0,
  });

  double get effectiveUnitPrice => unitPrice + optionsExtraPrice;
  double get totalPrice => effectiveUnitPrice * quantity;

  CartItemModel copyWithQuantity(int newQuantity) => CartItemModel(
        id: id,
        menuItemId: menuItemId,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        name: name,
        unitPrice: unitPrice,
        quantity: newQuantity,
        imageUrl: imageUrl,
        selectedOptions: selectedOptions,
        optionsExtraPrice: optionsExtraPrice,
      );

  factory CartItemModel.fromMenuItem({
    required String cartItemId,
    required MenuItemModel item,
    required String restaurantId,
    required String restaurantName,
    required int quantity,
    required Map<String, String> selectedOptions,
    required double optionsExtraPrice,
  }) =>
      CartItemModel(
        id: cartItemId,
        menuItemId: item.id,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        name: item.name,
        unitPrice: item.price,
        quantity: quantity,
        imageUrl: item.imageUrl,
        selectedOptions: selectedOptions,
        optionsExtraPrice: optionsExtraPrice,
      );

  @override
  List<Object?> get props => [id, menuItemId, selectedOptions, quantity];
}

