import 'package:flutter/foundation.dart';
import '../../../features/restaurant/domain/restaurant_repository.dart';
import '../../../features/restaurant/domain/restaurant_model.dart';
import '../../../features/restaurant/domain/menu_item_model.dart';

enum RestaurantLoadStatus { initial, loading, loaded, error }

class RestaurantProvider extends ChangeNotifier {
  final RestaurantRepository _repository;

  RestaurantLoadStatus _status = RestaurantLoadStatus.initial;
  List<RestaurantModel> _restaurants = [];
  List<RestaurantModel> _filteredRestaurants = [];
  RestaurantModel? _selectedRestaurant;
  List<MenuCategoryModel> _menuCategories = [];
  List<MenuItemModel> _menuItems = [];
  String _selectedCategory = 'All';
  List<MenuItemModel> _categoryItems = [];
  String? _errorMessage;

  RestaurantProvider({required RestaurantRepository repository})
      : _repository = repository;

  RestaurantLoadStatus get status => _status;
  List<RestaurantModel> get restaurants => _filteredRestaurants;
  List<RestaurantModel> get allRestaurants => _restaurants;
  List<MenuItemModel> get categoryItems => _categoryItems;
  List<RestaurantModel> get topRated =>
      [..._restaurants]..sort((a, b) => b.rating.compareTo(a.rating));
  RestaurantModel? get selectedRestaurant => _selectedRestaurant;
  List<MenuCategoryModel> get menuCategories => _menuCategories;
  List<MenuItemModel> get menuItems => _menuItems;
  String get selectedCategory => _selectedCategory;
  String? get errorMessage => _errorMessage;

  Map<String, List<MenuItemModel>> get itemsByCategory {
    final map = <String, List<MenuItemModel>>{};
    for (final category in _menuCategories) {
      map[category.id] = _menuItems
          .where((item) => item.categoryId == category.id)
          .toList();
    }
    return map;
  }

  Future<void> loadRestaurants() async {
    _status = RestaurantLoadStatus.loading;
    notifyListeners();

    final result = await _repository.getRestaurants();
    result.fold(
      (failure) {
        _status = RestaurantLoadStatus.error;
        _errorMessage = failure.message;
      },
      (restaurants) {
        _restaurants = restaurants;
        _filteredRestaurants = restaurants;
        _status = RestaurantLoadStatus.loaded;
        _errorMessage = null;
      },
    );
    notifyListeners();
  }

  Future<void> filterByCategory(String category) async {
    _selectedCategory = category;
    _categoryItems = [];
    
    if (category == 'All') {
      _filteredRestaurants = _restaurants;
    } else {
      _filteredRestaurants = _restaurants
          .where((r) =>
              r.cuisineType.toLowerCase() == category.toLowerCase() ||
              r.tags.any((t) => t.toLowerCase() == category.toLowerCase()))
          .toList();

      // If it's a specific category like Drinks or Desserts, also fetch matching items
      if (category == 'Drinks' || category == 'Desserts') {
        final result = await _repository.searchMenuItems(category);
        result.fold((_) {}, (items) {
          _categoryItems = items;
        });
      }
    }
    notifyListeners();
  }

  Future<void> loadRestaurantDetail(String restaurantId) async {
    _status = RestaurantLoadStatus.loading;
    _menuCategories = [];
    _menuItems = [];
    notifyListeners();

    final restaurantResult = await _repository.getRestaurantById(restaurantId);
    restaurantResult.fold(
      (failure) {
        _status = RestaurantLoadStatus.error;
        _errorMessage = failure.message;
        notifyListeners();
        return;
      },
      (restaurant) {
        _selectedRestaurant = restaurant;
      },
    );

    final categoriesResult = await _repository.getMenuCategories(restaurantId);
    categoriesResult.fold(
      (failure) {},
      (categories) {
        _menuCategories = categories;
      },
    );

    final itemsResult = await _repository.getMenuItems(restaurantId);
    itemsResult.fold(
      (failure) {
        _status = RestaurantLoadStatus.error;
        _errorMessage = failure.message;
      },
      (items) {
        _menuItems = items;
        _status = RestaurantLoadStatus.loaded;
        _errorMessage = null;
      },
    );
    notifyListeners();
  }
}

