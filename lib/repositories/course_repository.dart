import '../models/course.dart';
import '../services/course_service.dart';

/// Tahap 10: Repository Pattern
/// Lapisan abstraksi antara Provider dan Service/Data Source.
/// Jika sumber data berubah ke REST API/Supabase/DB lokal, cukup ganti Service
/// atau implementasi Repository tanpa mengubah Provider maupun UI.
class CourseRepository {
  final CourseService service;

  CourseRepository(this.service);

  Future<List<Course>> getCourses({bool simulateError = false}) {
    return service.loadCourses(simulateError: simulateError);
  }
}
