import '../models/meal.dart';
import '../models/saved_meal.dart';
import '../services/meal_api_service.dart';
import '../services/saved_meal_data_source.dart';

/// Repository FoodFinder: memisahkan Provider/UI dari detail REST API dan Supabase.
class FoodRepository {
  final MealApiService mealApiService;
  final SavedMealDataSource savedMealDataSource;

  const FoodRepository({
    required this.mealApiService,
    required this.savedMealDataSource,
  });

  // REST API (TheMealDB)
  Future<List<Meal>> searchMeals([String query = '']) =>
      mealApiService.searchMeals(query);

  Future<List<MealCategory>> getCategories() => mealApiService.getCategories();

  Future<List<Meal>> getMealsByCategory(String category) =>
      mealApiService.getMealsByCategory(category);

  Future<Meal?> getMealDetail(String id) => mealApiService.getMealDetail(id);

  // Database (Supabase / Local)
  Future<List<SavedMeal>> getSavedMeals() => savedMealDataSource.getSavedMeals();

  Future<SavedMeal> createSavedMeal(SavedMeal meal) =>
      savedMealDataSource.createSavedMeal(meal);

  Future<void> updateSavedMeal(int id, SavedMeal meal) =>
      savedMealDataSource.updateSavedMeal(id, meal);

  Future<void> deleteSavedMeal(int id) =>
      savedMealDataSource.deleteSavedMeal(id);
}
