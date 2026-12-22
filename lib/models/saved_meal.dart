/// Model data kuliner tersimpan (favorite, rating, catatan) di Supabase.
class SavedMeal {
  final int? id;
  final String studentId;
  final String mealId;
  final String mealName;
  final String category;
  final String area;
  final String thumbnailUrl;
  final int rating;
  final String note;
  final String status; // 'wishlist' | 'tried'
  final DateTime? createdAt;

  const SavedMeal({
    this.id,
    required this.studentId,
    required this.mealId,
    required this.mealName,
    this.category = '',
    this.area = '',
    this.thumbnailUrl = '',
    this.rating = 5,
    this.note = '',
    this.status = 'wishlist',
    this.createdAt,
  });

  factory SavedMeal.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['created_at'];
    return SavedMeal(
      id: json['id'] is num ? (json['id'] as num).toInt() : null,
      studentId: (json['student_id'] as String?) ?? '',
      mealId: (json['meal_id'] ?? '').toString(),
      mealName: (json['meal_name'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      area: (json['area'] as String?) ?? '',
      thumbnailUrl: (json['thumbnail_url'] as String?) ?? '',
      rating: json['rating'] is num ? (json['rating'] as num).toInt() : 5,
      note: (json['note'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'wishlist',
      createdAt: rawCreated is String ? DateTime.tryParse(rawCreated) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'student_id': studentId,
        'meal_id': mealId,
        'meal_name': mealName,
        'category': category,
        'area': area,
        'thumbnail_url': thumbnailUrl,
        'rating': rating,
        'note': note,
        'status': status,
      };

  SavedMeal copyWith({
    int? id,
    String? studentId,
    String? mealId,
    String? mealName,
    String? category,
    String? area,
    String? thumbnailUrl,
    int? rating,
    String? note,
    String? status,
    DateTime? createdAt,
  }) {
    return SavedMeal(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      mealId: mealId ?? this.mealId,
      mealName: mealName ?? this.mealName,
      category: category ?? this.category,
      area: area ?? this.area,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      rating: rating ?? this.rating,
      note: note ?? this.note,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
