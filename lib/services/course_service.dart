import 'dart:convert';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import '../models/course.dart';

/// Tahap 9: Service / Data Source
/// Bertanggung jawab penuh membaca & mem-parsing data JSON.
/// Tidak mengimpor widget/UI (separation of concerns).
class CourseService {
  final AssetBundle _bundle;
  final String _assetPath;
  final Duration simulatedDelay;

  CourseService({
    AssetBundle? bundle,
    String assetPath = 'assets/data/student_data.json',
    this.simulatedDelay = const Duration(milliseconds: 350),
  })  : _bundle = bundle ?? rootBundle,
        _assetPath = assetPath;

  Future<List<Course>> loadCourses({bool simulateError = false}) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    // Untuk eksperimen Kasus C (Tahap 15): simulasi kegagalan sumber data
    if (simulateError) {
      throw Exception(
        'Gagal memuat data course dari CourseService (simulasi error jaringan/JSON).',
      );
    }

    final jsonString = await _bundle.loadString(_assetPath);
    final data = jsonDecode(jsonString) as Map<String, dynamic>;
    final list = data['courses'] as List<dynamic>;

    return list
        .map((item) => Course.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
