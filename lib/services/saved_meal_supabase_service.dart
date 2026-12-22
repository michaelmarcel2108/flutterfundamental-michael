import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/saved_meal.dart';
import 'saved_meal_data_source.dart';

/// Implementasi CRUD Supabase untuk tabel `saved_meals` pada Project UTS FoodFinder.
class SavedMealSupabaseService implements SavedMealDataSource {
  final SupabaseClient? _client;

  SavedMealSupabaseService({SupabaseClient? client}) : _client = client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  static const String _table = 'saved_meals';

  @override
  Future<List<SavedMeal>> getSavedMeals() async {
    final data = await _supabase
        .from(_table)
        .select()
        .order('created_at', ascending: false);
    return (data as List<dynamic>)
        .map((row) => SavedMeal.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<SavedMeal> createSavedMeal(SavedMeal meal) async {
    final row = await _supabase
        .from(_table)
        .insert(meal.toJson())
        .select()
        .single();
    return SavedMeal.fromJson(row);
  }

  @override
  Future<void> updateSavedMeal(int id, SavedMeal meal) async {
    await _supabase.from(_table).update(meal.toJson()).eq('id', id);
  }

  @override
  Future<void> deleteSavedMeal(int id) async {
    await _supabase.from(_table).delete().eq('id', id);
  }
}
