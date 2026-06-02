import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../auth/domain/user_model.dart';

class OrderItemModel extends Equatable {
  final String menuItemId;
  final String name;
  final double unitPrice;
  final int quantity;
  final String imageUrl;
  final Map<String, String> selectedOptions;

  const OrderItemModel({
    required this.menuItemId,
    required this.name,
    required this.unitPrice,
    required this.quantity,
    required this.imageUrl,
    this.selectedOptions = const {},
  });

  double get totalPrice => unitPrice * quantity;

  factory OrderItemModel.fromMap(Map<String, dynamic> map) => OrderItemModel(
        menuItemId: map['menuItemId'] as String? ?? '',
        name: map['name'] as String? ?? '',
        unitPrice: (map['unitPrice'] as num?)?.toDouble() ?? 0.0,
        quantity: map['quantity'] as int? ?? 1,
        imageUrl: map['imageUrl'] as String? ?? '',
        selectedOptions: Map<String, String>.from(map['selectedOptions'] as Map? ?? {}),
      );

  Map<String, dynamic> toMap() => {
        'menuItemId': menuItemId,
        'name': name,
        'unitPrice': unitPrice,
        'quantity': quantity,
        'imageUrl': imageUrl,
        'selectedOptions': selectedOptions,
      };

  @override
  List<Object?> get props => [menuItemId, quantity, selectedOptions];
}

enum OrderStatus {
  placed,
  confirmed,
  preparing,
  outForDelivery,
  delivered;

  static OrderStatus fromString(String value) {
    switch (value) {
      case 'confirmed':
        return OrderStatus.confirmed;
      case 'preparing':
        return OrderStatus.preparing;
      case 'out_for_delivery':
        return OrderStatus.outForDelivery;
      case 'delivered':
        return OrderStatus.delivered;
      default:
        return OrderStatus.placed;
    }
  }

  String get value {
    switch (this) {
      case OrderStatus.placed:
        return 'placed';
      case OrderStatus.confirmed:
        return 'confirmed';
      case OrderStatus.preparing:
        return 'preparing';
      case OrderStatus.outForDelivery:
        return 'out_for_delivery';
      case OrderStatus.delivered:
        return 'delivered';
    }
  }
}

class OrderModel extends Equatable {
  final String id;
  final String userId;
  final String restaurantId;
  final String restaurantName;
  final List<OrderItemModel> items;
  final double totalPrice;
  final double deliveryFee;
  final AddressModel deliveryAddress;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    required this.totalPrice,
    required this.deliveryFee,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  int get itemCount => items.fold(0, (total, item) => total + item.quantity);

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    if (data.isEmpty) {
      return OrderModel(
        id: doc.id,
        userId: '',
        restaurantId: '',
        restaurantName: 'Unknown Restaurant',
        items: const [],
        totalPrice: 0.0,
        deliveryFee: 0.0,
        deliveryAddress: const AddressModel(
          id: '',
          label: '',
          street: '',
          city: '',
          lat: 0,
          lng: 0,
        ),
        paymentMethod: 'cash',
        status: OrderStatus.placed,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
    return OrderModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      restaurantId: data['restaurantId'] as String? ?? '',
      restaurantName: data['restaurantName'] as String? ?? '',
      items: (data['items'] as List<dynamic>? ?? [])
          .map((i) => OrderItemModel.fromMap(i as Map<String, dynamic>))
          .toList(),
      totalPrice: (data['totalPrice'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (data['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      deliveryAddress: AddressModel.fromMap(
        data['deliveryAddress'] as Map<String, dynamic>? ?? {},
      ),
      paymentMethod: data['paymentMethod'] as String? ?? 'cash',
      status: OrderStatus.fromString(data['status'] as String? ?? 'placed'),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'restaurantId': restaurantId,
        'restaurantName': restaurantName,
        'items': items.map((i) => i.toMap()).toList(),
        'totalPrice': totalPrice,
        'deliveryFee': deliveryFee,
        'deliveryAddress': deliveryAddress.toMap(),
        'paymentMethod': paymentMethod,
        'status': status.value,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  @override
  List<Object?> get props => [id, status, updatedAt];
}

