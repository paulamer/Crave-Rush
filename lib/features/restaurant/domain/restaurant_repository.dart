import 'package:dartz/dartz.dart';
import '../../../core/errors/failure.dart';
import 'restaurant_model.dart';
import 'menu_item_model.dart';

abstract class RestaurantRepository {
  Future<Either<Failure, List<RestaurantModel>>> getRestaurants();

  Future<Either<Failure, List<RestaurantModel>>> getRestaurantsByCuisine(String cuisine);

  Future<Either<Failure, RestaurantModel>> getRestaurantById(String restaurantId);

  Future<Either<Failure, List<MenuCategoryModel>>> getMenuCategories(String restaurantId);

  Future<Either<Failure, List<MenuItemModel>>> getMenuItems(String restaurantId);

  Future<Either<Failure, List<MenuItemModel>>> searchMenuItems(String query);

  Future<Either<Failure, List<RestaurantModel>>> searchRestaurants(String query);
}

