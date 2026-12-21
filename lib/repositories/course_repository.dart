import '../models/course.dart';
import '../services/course_data_source.dart';

/// Tahap 9: Repository Pattern untuk REST API & Supabase Database.
/// Tidak bergantung pada `package:http` maupun `supabase_flutter`.
class CourseRepository {
  final CourseDataSource dataSource;

  CourseRepository(this.dataSource);

  Future<List<Course>> getCourses() => dataSource.getCourses();

  Future<Course> createCourse(Course course) => dataSource.createCourse(course);

  Future<void> updateCourse(int id, Course course) =>
      dataSource.updateCourse(id, course);

  Future<void> deleteCourse(int id) => dataSource.deleteCourse(id);
}
