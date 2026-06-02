import 'package:equatable/equatable.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RestaurantModel extends Equatable {
  final String id;
  final String name;
  final String logoUrl;
  final String bannerUrl;
  final String cuisineType;
  final double rating;
  final int reviewCount;
  final int deliveryTimeMin;
  final double deliveryFee;
  final double minimumOrder;
  final bool isOpen;
  final List<String> tags;

  const RestaurantModel({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.bannerUrl,
    required this.cuisineType,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTimeMin,
    required this.deliveryFee,
    required this.minimumOrder,
    required this.isOpen,
    this.tags = const [],
  });

  factory RestaurantModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return RestaurantModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      logoUrl: data['logoUrl'] as String? ?? '',
      bannerUrl: data['bannerUrl'] as String? ?? '',
      cuisineType: data['cuisineType'] as String? ?? '',
      rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
      reviewCount: data['reviewCount'] as int? ?? 0,
      deliveryTimeMin: data['deliveryTime'] as int? ?? 30,
      deliveryFee: (data['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      minimumOrder: (data['minimumOrder'] as num?)?.toDouble() ?? 0.0,
      isOpen: data['isOpen'] as bool? ?? true,
      tags: (data['tags'] as List<dynamic>? ?? []).cast<String>(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'logoUrl': logoUrl,
        'bannerUrl': bannerUrl,
        'cuisineType': cuisineType,
        'rating': rating,
        'reviewCount': reviewCount,
        'deliveryTime': deliveryTimeMin,
        'deliveryFee': deliveryFee,
        'minimumOrder': minimumOrder,
        'isOpen': isOpen,
        'tags': tags,
      };

  @override
  List<Object?> get props => [id, name, cuisineType, rating];
}

class MenuCategoryModel extends Equatable {
  final String id;
  final String name;
  final int sortOrder;

  const MenuCategoryModel({
    required this.id,
    required this.name,
    required this.sortOrder,
  });

  factory MenuCategoryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return MenuCategoryModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      sortOrder: data['sortOrder'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, name, sortOrder];
}

