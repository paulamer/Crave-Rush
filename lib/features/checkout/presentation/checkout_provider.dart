import 'package:flutter/foundation.dart';
import '../domain/order_repository.dart';
import '../domain/order_model.dart';
import '../../auth/domain/user_model.dart';
import '../../cart/presentation/cart_provider.dart';

enum CheckoutStatus { idle, loading, success, error }

class CheckoutProvider extends ChangeNotifier {
  final OrderRepository _repository;

  CheckoutStatus _status = CheckoutStatus.idle;
  String? _placedOrderId;
  String? _errorMessage;
  AddressModel? _selectedAddress;
  String _paymentMethod = 'cash';

  CheckoutProvider({required OrderRepository repository}) : _repository = repository;

  CheckoutStatus get status => _status;
  String? get placedOrderId => _placedOrderId;
  String? get errorMessage => _errorMessage;
  AddressModel? get selectedAddress => _selectedAddress;
  String get paymentMethod => _paymentMethod;

  void selectAddress(AddressModel address) {
    _selectedAddress = address;
    notifyListeners();
  }

  void selectPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  Future<bool> placeOrder({
    required String userId,
    required CartProvider cartProvider,
    required double deliveryFee,
  }) async {
    if (_selectedAddress == null) {
      _errorMessage = 'Please select a delivery address.';
      notifyListeners();
      return false;
    }

    _status = CheckoutStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final orderItems = cartProvider.items
        .map((cartItem) => OrderItemModel(
              menuItemId: cartItem.menuItemId,
              name: cartItem.name,
              unitPrice: cartItem.effectiveUnitPrice,
              quantity: cartItem.quantity,
              imageUrl: cartItem.imageUrl,
              selectedOptions: cartItem.selectedOptions,
            ))
        .toList();

    final result = await _repository.placeOrder(
      userId: userId,
      restaurantId: cartProvider.restaurantId ?? '',
      restaurantName: cartProvider.restaurantName ?? '',
      items: orderItems,
      totalPrice: cartProvider.subtotal + deliveryFee,
      deliveryFee: deliveryFee,
      deliveryAddress: _selectedAddress!,
      paymentMethod: _paymentMethod,
    );

    return result.fold(
      (failure) {
        _status = CheckoutStatus.error;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (orderId) {
        _placedOrderId = orderId;
        _status = CheckoutStatus.success;
        cartProvider.clearCart();
        notifyListeners();
        return true;
      },
    );
  }

  void reset() {
    _status = CheckoutStatus.idle;
    _placedOrderId = null;
    _errorMessage = null;
    _selectedAddress = null;
    _paymentMethod = 'cash';
    notifyListeners();
  }
}

