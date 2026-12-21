import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../repositories/course_repository.dart';

/// Siklus state asynchronous (Tahap 5): Initial, Loading, Success, Empty, Error.
enum CourseLoadState { initial, loading, success, empty, error }

/// CourseProvider (ChangeNotifier) — Single Source of Truth untuk CRUD & Favorites.
///
/// Catatan arsitektur (Tahap 9 & 16):
/// - Tidak mengimpor `package:http` maupun `supabase_flutter`.
/// - Tidak menyimpan `BuildContext`.
/// - Semua akses data melewati `CourseRepository`.
/// - Favorites tetap memakai `code` sebagai kunci & dibersihkan saat course dihapus.
class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  CourseLoadState _loadState = CourseLoadState.initial;
  List<Course> _courses = const [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _error;
  bool _isDisposed = false;

  // Seed awal favorit konsisten dengan Course Explorer v2 (Pertemuan 6)
  final Set<String> _favorites = {'MOB01', 'MOB03'};

  CourseLoadState get loadState => _loadState;
  List<Course> get courses => List.unmodifiable(_courses);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  Set<String> get favorites => Set.unmodifiable(_favorites);

  int get totalCourses => _courses.length;
  int get favoriteCount => favoriteCourses.length;
  int get totalCredits =>
      _courses.fold<int>(0, (sum, course) => sum + course.credits);

  List<Course> get favoriteCourses =>
      _courses.where((course) => _favorites.contains(course.code)).toList();

  bool isFavorite(String code) => _favorites.contains(code);

  void toggleFavorite(String code) {
    if (_favorites.contains(code)) {
      _favorites.remove(code);
    } else {
      _favorites.add(code);
    }
    _safeNotifyListeners();
  }

  /// Tahap 2, 5 & 12: GET / SELECT — mengganti isi list, bukan append.
  Future<void> loadCourses() async {
    _isLoading = true;
    _error = null;
    _loadState = CourseLoadState.loading;
    _safeNotifyListeners();

    try {
      final loaded = await repository.getCourses();
      _courses = loaded;
      _loadState =
          loaded.isEmpty ? CourseLoadState.empty : CourseLoadState.success;
    } catch (e) {
      _error = _cleanError(e);
      _loadState = CourseLoadState.error;
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
  }

  /// Tahap 6 & 13: POST / INSERT dengan guard `isSaving` anti submit ganda.
  Future<Course> createCourse(Course course) async {
    if (_isSaving) {
      throw Exception('Permintaan sedang diproses, mohon tunggu.');
    }
    _isSaving = true;
    _safeNotifyListeners();
    try {
      final created = await repository.createCourse(course);
      await loadCourses();
      return created;
    } finally {
      _isSaving = false;
      _safeNotifyListeners();
    }
  }

  /// Tahap 7 & 14: PUT/PATCH / UPDATE berdasarkan `id`.
  Future<void> updateCourse(int id, Course course) async {
    if (_isSaving) {
      throw Exception('Permintaan sedang diproses, mohon tunggu.');
    }
    _isSaving = true;
    _safeNotifyListeners();
    try {
      await repository.updateCourse(id, course);
      await loadCourses();
    } finally {
      _isSaving = false;
      _safeNotifyListeners();
    }
  }

  /// Tahap 8 & 15: DELETE berdasarkan `id` + bersihkan favorites agar tidak yatim.
  Future<void> deleteCourse(Course course) async {
    if (course.id == null) {
      throw Exception('ID course tidak ditemukan.');
    }
    if (_isSaving) {
      throw Exception('Permintaan sedang diproses, mohon tunggu.');
    }
    _isSaving = true;
    _safeNotifyListeners();
    try {
      await repository.deleteCourse(course.id!);
      _favorites.remove(course.code);
      await loadCourses();
    } finally {
      _isSaving = false;
      _safeNotifyListeners();
    }
  }

  String _cleanError(Object error) {
    final raw = error.toString();
    return raw.startsWith('Exception: ') ? raw.substring(11) : raw;
  }

  void _safeNotifyListeners() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
