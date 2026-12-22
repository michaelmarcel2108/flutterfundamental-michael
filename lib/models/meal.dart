/// Model data kuliner dari REST API TheMealDB.
class Meal {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnailUrl;
  final String youtubeUrl;
  final List<String> ingredients;

  const Meal({
    required this.id,
    required this.name,
    this.category = '',
    this.area = '',
    this.instructions = '',
    this.thumbnailUrl = '',
    this.youtubeUrl = '',
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    final parsedIngredients = <String>[];
    for (var i = 1; i <= 20; i++) {
      final ing = (json['strIngredient$i'] as String?)?.trim() ?? '';
      final measure = (json['strMeasure$i'] as String?)?.trim() ?? '';
      if (ing.isNotEmpty) {
        parsedIngredients.add(measure.isEmpty ? ing : '$measure $ing');
      }
    }

    return Meal(
      id: (json['idMeal'] ?? '').toString(),
      name: (json['strMeal'] as String?)?.trim() ?? 'Unknown Meal',
      category: (json['strCategory'] as String?)?.trim() ?? '',
      area: (json['strArea'] as String?)?.trim() ?? '',
      instructions: (json['strInstructions'] as String?)?.trim() ?? '',
      thumbnailUrl: (json['strMealThumb'] as String?)?.trim() ?? '',
      youtubeUrl: (json['strYoutube'] as String?)?.trim() ?? '',
      ingredients: parsedIngredients,
    );
  }

  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strCategory': category,
        'strArea': area,
        'strInstructions': instructions,
        'strMealThumb': thumbnailUrl,
        'strYoutube': youtubeUrl,
      };
}

/// Model kategori kuliner dari REST API TheMealDB.
class MealCategory {
  final String id;
  final String name;
  final String thumbnailUrl;
  final String description;

  const MealCategory({
    required this.id,
    required this.name,
    this.thumbnailUrl = '',
    this.description = '',
  });

  factory MealCategory.fromJson(Map<String, dynamic> json) {
    return MealCategory(
      id: (json['idCategory'] ?? '').toString(),
      name: (json['strCategory'] as String?)?.trim() ?? '',
      thumbnailUrl: (json['strCategoryThumb'] as String?)?.trim() ?? '',
      description: (json['strCategoryDescription'] as String?)?.trim() ?? '',
    );
  }
}
