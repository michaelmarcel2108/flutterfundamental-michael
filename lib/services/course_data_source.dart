import '../models/course.dart';

/// Tahap 9: Kontrak Abstrak Sumber Data Course.
/// Memungkinkan perpindahan sumber data (Local <-> REST API <-> Supabase)
/// hanya dari `main.dart` tanpa mengubah Repository, Provider, maupun Screen.
abstract class CourseDataSource {
  Future<List<Course>> getCourses();
  Future<Course> createCourse(Course course);
  Future<void> updateCourse(int id, Course course);
  Future<void> deleteCourse(int id);
}
