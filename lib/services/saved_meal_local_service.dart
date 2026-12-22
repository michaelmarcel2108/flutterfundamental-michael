import '../constants/app_constants.dart';
import '../models/saved_meal.dart';
import 'saved_meal_data_source.dart';

/// Implementasi in-memory untuk pengujian dan mode offline tanpa backend.
class SavedMealLocalService implements SavedMealDataSource {
  final Duration simulatedDelay;
  int _nextId = 3;

  final List<SavedMeal> _items = [
    SavedMeal(
      id: 1,
      studentId: studentId,
      mealId: '52772',
      mealName: 'Teriyaki Chicken Casserole',
      category: 'Chicken',
      area: 'Japanese',
      thumbnailUrl:
          'https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg',
      rating: 5,
      note: 'Saus teriyaki manis gurih, cocok untuk makan malam.',
      status: 'tried',
      createdAt: DateTime(2026, 12, 20),
    ),
    SavedMeal(
      id: 2,
      studentId: studentId,
      mealId: '52771',
      mealName: 'Spicy Arrabiata Penne',
      category: 'Vegetarian',
      area: 'Italian',
      thumbnailUrl:
          'https://www.themealdb.com/images/media/meals/ustsqw1468250014.jpg',
      rating: 4,
      note: 'Ingin dicoba akhir pekan nanti dengan cabai segar.',
      status: 'wishlist',
      createdAt: DateTime(2026, 12, 21),
    ),
  ];

  SavedMealLocalService({
    this.simulatedDelay = const Duration(milliseconds: 150),
  });

  @override
  Future<List<SavedMeal>> getSavedMeals() async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    return List<SavedMeal>.unmodifiable(_items);
  }

  @override
  Future<SavedMeal> createSavedMeal(SavedMeal meal) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    final created = meal.copyWith(
      id: _nextId++,
      createdAt: DateTime.now(),
    );
    _items.insert(0, created);
    return created;
  }

  @override
  Future<void> updateSavedMeal(int id, SavedMeal meal) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx == -1) {
      throw Exception('Data kuliner dengan id $id tidak ditemukan.');
    }
    _items[idx] = meal.copyWith(id: id, createdAt: _items[idx].createdAt);
  }

  @override
  Future<void> deleteSavedMeal(int id) async {
    if (simulatedDelay > Duration.zero) {
      await Future.delayed(simulatedDelay);
    }
    _items.removeWhere((e) => e.id == id);
  }
}
