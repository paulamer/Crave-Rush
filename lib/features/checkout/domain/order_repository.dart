import 'package:dartz/dartz.dart';
import '../../../core/errors/failure.dart';
import 'order_model.dart';
import '../../auth/domain/user_model.dart';

abstract class OrderRepository {
  Future<Either<Failure, String>> placeOrder({
    required String userId,
    required String restaurantId,
    required String restaurantName,
    required List<OrderItemModel> items,
    required double totalPrice,
    required double deliveryFee,
    required AddressModel deliveryAddress,
    required String paymentMethod,
  });

  Stream<OrderModel> watchOrder(String orderId);

  Future<Either<Failure, List<OrderModel>>> getUserOrders(String userId);

  Future<Either<Failure, OrderModel>> getOrderById(String orderId);
}

