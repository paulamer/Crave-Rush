import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../core/errors/failure.dart';
import '../domain/restaurant_repository.dart';
import '../domain/restaurant_model.dart';
import '../domain/menu_item_model.dart';

class RestaurantRepositoryImpl implements RestaurantRepository {
  final FirebaseFirestore _firestore;

  const RestaurantRepositoryImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  @override
  Future<Either<Failure, List<RestaurantModel>>> getRestaurants() async {
    try {
      final snapshot = await _firestore.collection('restaurants').get();
      final restaurants = snapshot.docs
          .map(RestaurantModel.fromFirestore)
          .toList();
      return Right(restaurants);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RestaurantModel>>> getRestaurantsByCuisine(
      String cuisine) async {
    try {
      final snapshot = await _firestore
          .collection('restaurants')
          .where('cuisineType', isEqualTo: cuisine)
          .get();
      return Right(snapshot.docs.map(RestaurantModel.fromFirestore).toList());
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, RestaurantModel>> getRestaurantById(
      String restaurantId) async {
    try {
      final doc =
          await _firestore.collection('restaurants').doc(restaurantId).get();
      if (!doc.exists) return const Left(NotFoundFailure());
      return Right(RestaurantModel.fromFirestore(doc));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MenuCategoryModel>>> getMenuCategories(
      String restaurantId) async {
    try {
      final snapshot = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('categories')
          .orderBy('sortOrder')
          .get();
      return Right(snapshot.docs.map(MenuCategoryModel.fromFirestore).toList());
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MenuItemModel>>> getMenuItems(
      String restaurantId) async {
    try {
      final snapshot = await _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('menuItems')
          .where('isAvailable', isEqualTo: true)
          .get();
      final items = snapshot.docs
          .map((doc) => MenuItemModel.fromFirestore(doc, restaurantId: restaurantId))
          .toList();
      return Right(items);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MenuItemModel>>> searchMenuItems(String query) async {
    try {
      final lower = query.toLowerCase();
      final restaurants = await _firestore.collection('restaurants').get();
      final List<MenuItemModel> results = [];

      for (final restaurantDoc in restaurants.docs) {
        // Fetch categories to check if the category name matches the query
        final categoriesSnapshot = await restaurantDoc.reference
            .collection('categories')
            .get();
        
        final matchingCategoryIds = categoriesSnapshot.docs
            .where((doc) => (doc.data()['name'] as String? ?? '')
                .toLowerCase()
                .contains(lower))
            .map((doc) => doc.id)
            .toSet();

        final items = await restaurantDoc.reference
            .collection('menuItems')
            .where('isAvailable', isEqualTo: true)
            .get();

        for (final itemDoc in items.docs) {
          final item = MenuItemModel.fromFirestore(itemDoc,
              restaurantId: restaurantDoc.id);
          
          final matchesCategory = matchingCategoryIds.contains(item.categoryId);
          
          if (item.name.toLowerCase().contains(lower) ||
              item.description.toLowerCase().contains(lower) ||
              matchesCategory) {
            results.add(item);
          }
        }
      }
      return Right(results);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<RestaurantModel>>> searchRestaurants(
      String query) async {
    try {
      final lower = query.toLowerCase();
      final snapshot = await _firestore.collection('restaurants').get();
      final results = snapshot.docs
          .map(RestaurantModel.fromFirestore)
          .where((r) =>
              r.name.toLowerCase().contains(lower) ||
              r.cuisineType.toLowerCase().contains(lower) ||
              r.tags.any((t) => t.toLowerCase().contains(lower)))
          .toList();
      return Right(results);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}

