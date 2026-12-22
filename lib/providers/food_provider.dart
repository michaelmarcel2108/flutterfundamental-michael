import 'package:flutter/foundation.dart';
import '../models/meal.dart';
import '../models/saved_meal.dart';
import '../repositories/food_repository.dart';

/// State management FoodFinder menggunakan ChangeNotifier + Repository pattern.
class FoodProvider extends ChangeNotifier {
  final FoodRepository _repository;

  FoodProvider(this._repository);

  // Katalog REST API state
  List<Meal> _meals = const [];
  List<MealCategory> _categories = const [];
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  bool _isLoadingCatalog = false;
  String? _catalogError;

  // Saved / Favorite database state
  List<SavedMeal> _savedMeals = const [];
  bool _isLoadingSaved = false;
  bool _isSaving = false;
  String? _savedError;
  String _savedStatusFilter = 'all'; // 'all' | 'wishlist' | 'tried'

  List<Meal> get meals => _meals;
  List<MealCategory> get categories => _categories;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isLoadingCatalog => _isLoadingCatalog;
  String? get catalogError => _catalogError;

  List<SavedMeal> get savedMeals => _savedMeals;
  bool get isLoadingSaved => _isLoadingSaved;
  bool get isSaving => _isSaving;
  String? get savedError => _savedError;
  String get savedStatusFilter => _savedStatusFilter;

  List<SavedMeal> get filteredSavedMeals {
    if (_savedStatusFilter == 'all') return _savedMeals;
    return _savedMeals
        .where((item) => item.status == _savedStatusFilter)
        .toList();
  }

  int get wishlistCount =>
      _savedMeals.where((item) => item.status == 'wishlist').length;

  int get triedCount =>
      _savedMeals.where((item) => item.status == 'tried').length;

  bool isMealSaved(String mealId) =>
      _savedMeals.any((item) => item.mealId == mealId);

  SavedMeal? getSavedMealByMealId(String mealId) {
    for (final item in _savedMeals) {
      if (item.mealId == mealId) return item;
    }
    return null;
  }

  /// Muat awal katalog REST API + daftar tersimpan dari database.
  Future<void> initialize() async {
    await Future.wait([
      loadCatalog(),
      loadSavedMeals(),
    ]);
  }

  Future<void> loadCatalog() async {
    _isLoadingCatalog = true;
    _catalogError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getCategories(),
        _selectedCategory != 'Semua'
            ? _repository.getMealsByCategory(_selectedCategory)
            : _repository.searchMeals(_searchQuery),
      ]);
      _categories = results[0] as List<MealCategory>;
      _meals = results[1] as List<Meal>;
    } catch (e) {
      _catalogError = _cleanError(e);
    } finally {
      _isLoadingCatalog = false;
      notifyListeners();
    }
  }

  Future<void> searchMeals(String query) async {
    _searchQuery = query.trim();
    _selectedCategory = 'Semua';
    _isLoadingCatalog = true;
    _catalogError = null;
    notifyListeners();

    try {
      _meals = await _repository.searchMeals(_searchQuery);
    } catch (e) {
      _catalogError = _cleanError(e);
    } finally {
      _isLoadingCatalog = false;
      notifyListeners();
    }
  }

  Future<void> selectCategory(String category) async {
    _selectedCategory = category;
    _searchQuery = '';
    _isLoadingCatalog = true;
    _catalogError = null;
    notifyListeners();

    try {
      _meals = category == 'Semua'
          ? await _repository.searchMeals()
          : await _repository.getMealsByCategory(category);
    } catch (e) {
      _catalogError = _cleanError(e);
    } finally {
      _isLoadingCatalog = false;
      notifyListeners();
    }
  }

  Future<Meal?> fetchMealDetail(String id) async {
    return _repository.getMealDetail(id);
  }

  Future<void> loadSavedMeals() async {
    _isLoadingSaved = true;
    _savedError = null;
    notifyListeners();

    try {
      _savedMeals = await _repository.getSavedMeals();
    } catch (e) {
      _savedError = _cleanError(e);
    } finally {
      _isLoadingSaved = false;
      notifyListeners();
    }
  }

  void setSavedStatusFilter(String filter) {
    _savedStatusFilter = filter;
    notifyListeners();
  }

  Future<bool> saveMeal(SavedMeal meal) async {
    if (_isSaving) return false;
    _isSaving = true;
    _savedError = null;
    notifyListeners();

    try {
      await _repository.createSavedMeal(meal);
      _savedMeals = await _repository.getSavedMeals();
      return true;
    } catch (e) {
      _savedError = _cleanError(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateSavedMeal(int id, SavedMeal meal) async {
    if (_isSaving) return false;
    _isSaving = true;
    _savedError = null;
    notifyListeners();

    try {
      await _repository.updateSavedMeal(id, meal);
      _savedMeals = await _repository.getSavedMeals();
      return true;
    } catch (e) {
      _savedError = _cleanError(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteSavedMeal(int id) async {
    if (_isSaving) return false;
    _isSaving = true;
    _savedError = null;
    notifyListeners();

    try {
      await _repository.deleteSavedMeal(id);
      _savedMeals = await _repository.getSavedMeals();
      return true;
    } catch (e) {
      _savedError = _cleanError(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  String _cleanError(Object error) {
    final msg = error.toString();
    return msg.startsWith('Exception: ') ? msg.substring(11) : msg;
  }
}
