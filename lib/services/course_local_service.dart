import '../models/course.dart';
import 'course_data_source.dart';

/// Data source simulasi in-memory untuk pengujian CRUD offline (tanpa credential)
/// ketika `DATA_SOURCE=local` di `AppConfig`.
/// Mendukung simulasi error, empty state, dan delay jaringan.
class CourseLocalService implements CourseDataSource {
  final Duration simulatedDelay;
  bool simulateError = false;
  bool simulateEmpty = false;

  int _nextId = 6;
  final List<Course> _store = [
    const Course(id: 1, code: 'MOB01', title: 'Git & GitHub', credits: 2, status: 'done'),
    const Course(id: 2, code: 'MOB02', title: 'Dart Fundamentals', credits: 2, status: 'done'),
    const Course(id: 3, code: 'MOB03', title: 'Flutter UI Fundamentals', credits: 3, status: 'active'),
    const Course(id: 4, code: 'MOB04', title: 'Navigation', credits: 2, status: 'planned'),
    const Course(id: 5, code: 'MOB05', title: 'State Management', credits: 3, status: 'planned'),
  ];

  CourseLocalService({this.simulatedDelay = const Duration(milliseconds: 250)});

  Future<void> _delay() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
  }

  @override
  Future<List<Course>> getCourses() async {
    await _delay();
    if (simulateError) {
      throw Exception('Gagal mengambil course (simulasi HTTP 404 / koneksi terputus).');
    }
    if (simulateEmpty) {
      return [];
    }
    return List<Course>.unmodifiable(_store);
  }

  @override
  Future<Course> createCourse(Course course) async {
    await _delay();
    if (simulateError) {
      throw Exception('Gagal membuat course (simulasi server error).');
    }
    final duplicate = _store.any(
      (c) => c.code.toLowerCase() == course.code.toLowerCase(),
    );
    if (duplicate) {
      throw Exception('Kode course "${course.code}" sudah ada (duplikat).');
    }
    final created = course.copyWith(id: _nextId++);
    _store.add(created);
    return created;
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    await _delay();
    if (simulateError) {
      throw Exception('Gagal memperbarui course (simulasi error).');
    }
    final idx = _store.indexWhere((c) => c.id == id);
    if (idx == -1) {
      throw Exception('Course dengan id=$id tidak ditemukan (HTTP 404).');
    }
    _store[idx] = course.copyWith(id: id);
  }

  @override
  Future<void> deleteCourse(int id) async {
    await _delay();
    if (simulateError) {
      throw Exception('Gagal menghapus course (simulasi error).');
    }
    final before = _store.length;
    _store.removeWhere((c) => c.id == id);
    if (_store.length == before) {
      throw Exception('Course dengan id=$id tidak ditemukan (HTTP 404).');
    }
  }
}
