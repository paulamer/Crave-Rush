import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import '../../../core/errors/failure.dart';
import '../domain/order_repository.dart';
import '../domain/order_model.dart';
import '../../auth/domain/user_model.dart';

class OrderRepositoryImpl implements OrderRepository {
  final FirebaseFirestore _firestore;
  final Uuid _uuid;

  OrderRepositoryImpl({
    required FirebaseFirestore firestore,
    required Uuid uuid,
  })  : _firestore = firestore,
        _uuid = uuid;

  @override
  Future<Either<Failure, String>> placeOrder({
    required String userId,
    required String restaurantId,
    required String restaurantName,
    required List<OrderItemModel> items,
    required double totalPrice,
    required double deliveryFee,
    required AddressModel deliveryAddress,
    required String paymentMethod,
  }) async {
    try {
      final orderId = _uuid.v4();
      final now = DateTime.now();
      final order = OrderModel(
        id: orderId,
        userId: userId,
        restaurantId: restaurantId,
        restaurantName: restaurantName,
        items: items,
        totalPrice: totalPrice,
        deliveryFee: deliveryFee,
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        status: OrderStatus.placed,
        createdAt: now,
        updatedAt: now,
      );
      await _firestore.collection('orders').doc(orderId).set(order.toMap());
      return Right(orderId);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Stream<OrderModel> watchOrder(String orderId) {
    return _firestore
        .collection('orders')
        .doc(orderId)
        .snapshots()
        .map(OrderModel.fromFirestore);
  }

  @override
  Future<Either<Failure, List<OrderModel>>> getUserOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .get();
      
      final orders = snapshot.docs.map(OrderModel.fromFirestore).toList();
      // Sort in-memory descending by createdAt to bypass Firestore composite index requirement
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return Right(orders);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderModel>> getOrderById(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (!doc.exists) return const Left(NotFoundFailure());
      return Right(OrderModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}

