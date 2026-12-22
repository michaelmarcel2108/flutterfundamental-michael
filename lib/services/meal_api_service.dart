import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meal.dart';

/// Service REST API publik TheMealDB untuk katalog kuliner FoodFinder.
class MealApiService {
  static const String defaultBaseUrl = 'https://www.themealdb.com/api/json/v1/1';

  final String baseUrl;
  final http.Client _client;

  MealApiService({
    this.baseUrl = defaultBaseUrl,
    http.Client? client,
  }) : _client = client ?? http.Client();

  Uri _buildUri(String path, [Map<String, String>? query]) {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$normalized/$path').replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw Exception('Gagal memuat data kuliner (HTTP ${response.statusCode}).');
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format response JSON tidak sesuai.');
      }
      return decoded;
    } on TimeoutException {
      throw Exception('Waktu koneksi ke TheMealDB habis. Periksa jaringan Anda.');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet atau server tidak terjangkau.');
    } on FormatException catch (e) {
      throw Exception('Format data API tidak valid: ${e.message}');
    }
  }

  /// Mencari makanan berdasarkan kata kunci (default kosong = daftar awal).
  Future<List<Meal>> searchMeals([String query = '']) async {
    final data = await _getJson(_buildUri('search.php', {'s': query.trim()}));
    final list = data['meals'];
    if (list == null) return const [];
    if (list is! List) throw const FormatException('Field meals bukan List.');
    return list
        .map((item) => Meal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil daftar kategori kuliner dari TheMealDB.
  Future<List<MealCategory>> getCategories() async {
    final data = await _getJson(_buildUri('categories.php'));
    final list = data['categories'];
    if (list == null) return const [];
    if (list is! List) {
      throw const FormatException('Field categories bukan List.');
    }
    return list
        .map((item) => MealCategory.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil daftar makanan berdasarkan kategori tertentu.
  Future<List<Meal>> getMealsByCategory(String category) async {
    final data = await _getJson(_buildUri('filter.php', {'c': category}));
    final list = data['meals'];
    if (list == null) return const [];
    if (list is! List) throw const FormatException('Field meals bukan List.');
    return list
        .map((item) {
          final map = item as Map<String, dynamic>;
          return Meal.fromJson({
            ...map,
            'strCategory': map['strCategory'] ?? category,
          });
        })
        .toList();
  }

  /// Mengambil detail lengkap satu makanan berdasarkan idMeal.
  Future<Meal?> getMealDetail(String id) async {
    final data = await _getJson(_buildUri('lookup.php', {'i': id}));
    final list = data['meals'];
    if (list is! List || list.isEmpty) return null;
    return Meal.fromJson(list.first as Map<String, dynamic>);
  }
}
