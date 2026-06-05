import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class FoodProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<FoodItemModel> _allItems = [];
  List<FoodItemModel> _featuredItems = [];
  List<FoodItemModel> _filteredItems = [];
  List<FoodItemModel> _favourites = [];
  int? _selectedCategoryId;
  bool _loading = false;

  List<CategoryModel> get categories => _categories;
  List<FoodItemModel> get allItems => _allItems;
  List<FoodItemModel> get featuredItems => _featuredItems;
  List<FoodItemModel> get filteredItems => _filteredItems;
  List<FoodItemModel> get favourites => _favourites;
  int? get selectedCategoryId => _selectedCategoryId;
  bool get loading => _loading;

  Future<void> loadCategories() async {
    try {
      final res = await ApiService.getCategories();
      if (res['success'] == true)
        _categories = (res['categories'] as List).map((c) => CategoryModel.fromJson(c)).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadFoodItems({int? categoryId, String? search}) async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiService.getFoodItems(categoryId: categoryId, search: search);
      if (res['success'] == true) {
        _filteredItems = (res['items'] as List).map((i) => FoodItemModel.fromJson(i)).toList();
        if (categoryId == null && (search == null || search.isEmpty)) {
          _allItems = List.from(_filteredItems);
        }
      }
    } catch (_) {}
    _loading = false; notifyListeners();
  }

  Future<void> loadFeatured() async {
    try {
      final res = await ApiService.getFoodItems(featured: true);
      if (res['success'] == true)
        _featuredItems = (res['items'] as List).map((i) => FoodItemModel.fromJson(i)).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> loadFavourites() async {
    try {
      final res = await ApiService.getFavourites();
      if (res['success'] == true)
        _favourites = (res['favourites'] as List).map((i) => FoodItemModel.fromJson(i)).toList();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleFavourite(int foodItemId) async {
    final exists = _favourites.any((f) => f.id == foodItemId);
    if (exists) {
      await ApiService.removeFavourite(foodItemId);
      _favourites.removeWhere((f) => f.id == foodItemId);
    } else {
      await ApiService.addFavourite(foodItemId);
      await loadFavourites();
      return;
    }
    notifyListeners();
  }

  bool isFavourite(int foodItemId) => _favourites.any((f) => f.id == foodItemId);

  void selectCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    loadFoodItems(categoryId: categoryId);
  }
}
