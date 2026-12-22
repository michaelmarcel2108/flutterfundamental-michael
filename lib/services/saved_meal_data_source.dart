import '../models/saved_meal.dart';

/// Kontrak data source untuk penyimpanan kuliner favorit/catatan (CRUD).
abstract class SavedMealDataSource {
  Future<List<SavedMeal>> getSavedMeals();
  Future<SavedMeal> createSavedMeal(SavedMeal meal);
  Future<void> updateSavedMeal(int id, SavedMeal meal);
  Future<void> deleteSavedMeal(int id);
}
