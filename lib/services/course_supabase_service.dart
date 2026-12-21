import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/course.dart';
import 'course_data_source.dart';

/// Tahap 12, 13, 14 & 15: Implementasi Supabase Database (PostgreSQL).
/// Pastikan `Supabase.initialize(url: ..., anonKey: ...)` telah dipanggil
/// di `main()` sebelum instance ini digunakan.
///
/// KEAMANAN: Gunakan hanya anon/publishable key pada client Flutter.
/// Jangan pernah menaruh `service_role` key di source code client.
class CourseSupabaseService implements CourseDataSource {
  final SupabaseClient? _client;

  CourseSupabaseService({SupabaseClient? client}) : _client = client;

  SupabaseClient get _supabase => _client ?? Supabase.instance.client;

  static const String _table = 'courses';

  @override
  Future<List<Course>> getCourses() async {
    // Tahap 12: SELECT
    final data = await _supabase.from(_table).select().order('id');
    return (data as List<dynamic>)
        .map((row) => Course.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Course> createCourse(Course course) async {
    // Tahap 13: INSERT
    final row = await _supabase
        .from(_table)
        .insert(course.toJson())
        .select()
        .single();
    return Course.fromJson(row);
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    // Tahap 14: UPDATE
    await _supabase.from(_table).update(course.toJson()).eq('id', id);
  }

  @override
  Future<void> deleteCourse(int id) async {
    // Tahap 15: DELETE
    await _supabase.from(_table).delete().eq('id', id);
  }
}
