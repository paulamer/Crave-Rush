import 'package:flutter/foundation.dart';
import '../../checkout/domain/order_repository.dart';
import '../../checkout/domain/order_model.dart';

enum OrdersStatus { initial, loading, loaded, error }

class OrdersProvider extends ChangeNotifier {
  final OrderRepository _repository;

  OrdersStatus _status = OrdersStatus.initial;
  List<OrderModel> _orders = [];
  String? _errorMessage;

  OrdersProvider({required OrderRepository repository}) : _repository = repository;

  OrdersStatus get status => _status;
  List<OrderModel> get orders => _orders;
  String? get errorMessage => _errorMessage;

  Future<void> loadUserOrders(String userId) async {
    _status = OrdersStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _repository.getUserOrders(userId);
    result.fold(
      (failure) {
        _status = OrdersStatus.error;
        _errorMessage = failure.message;
      },
      (orders) {
        _orders = orders;
        _status = OrdersStatus.loaded;
      },
    );
    notifyListeners();
  }

  Stream<OrderModel> watchOrder(String orderId) =>
      _repository.watchOrder(orderId);
}

