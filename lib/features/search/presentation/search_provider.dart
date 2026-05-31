import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../restaurant/domain/restaurant_repository.dart';
import '../../restaurant/domain/restaurant_model.dart';
import '../../restaurant/domain/menu_item_model.dart';

enum SearchStatus { idle, loading, loaded, error }

class SearchProvider extends ChangeNotifier {
  final RestaurantRepository _repository;
  Timer? _debounceTimer;

  SearchStatus _status = SearchStatus.idle;
  List<RestaurantModel> _restaurantResults = [];
  List<MenuItemModel> _menuItemResults = [];
  String _query = '';
  String? _errorMessage;

  SearchProvider({required RestaurantRepository repository})
      : _repository = repository;

  SearchStatus get status => _status;
  List<RestaurantModel> get restaurantResults => _restaurantResults;
  List<MenuItemModel> get menuItemResults => _menuItemResults;
  String get query => _query;
  String? get errorMessage => _errorMessage;
  bool get hasResults =>
      _restaurantResults.isNotEmpty || _menuItemResults.isNotEmpty;

  void search(String query) {
    _query = query;
    _debounceTimer?.cancel();

    if (query.trim().isEmpty) {
      _status = SearchStatus.idle;
      _restaurantResults = [];
      _menuItemResults = [];
      notifyListeners();
      return;
    }

    _status = SearchStatus.loading;
    notifyListeners();

    _debounceTimer = Timer(const Duration(milliseconds: 300), () async {
      await _performSearch(query.trim());
    });
  }

  Future<void> _performSearch(String query) async {
    final restaurantFuture = _repository.searchRestaurants(query);
    final itemFuture = _repository.searchMenuItems(query);

    final results = await Future.wait([restaurantFuture, itemFuture]);

    results[0].fold(
      (failure) {
        _status = SearchStatus.error;
        _errorMessage = failure.message;
        notifyListeners();
      },
      (restaurants) {
        _restaurantResults = restaurants as List<RestaurantModel>;
      },
    );

    results[1].fold(
      (failure) {},
      (items) {
        _menuItemResults = items as List<MenuItemModel>;
      },
    );

    _status = SearchStatus.loaded;
    notifyListeners();
  }

  void clearSearch() {
    _debounceTimer?.cancel();
    _query = '';
    _status = SearchStatus.idle;
    _restaurantResults = [];
    _menuItemResults = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}

