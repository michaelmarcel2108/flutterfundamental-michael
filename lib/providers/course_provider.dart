import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../repositories/course_repository.dart';

/// Enum representasi siklus async state (Tahap 11).
enum CourseLoadState { initial, loading, success, error }

/// Tahap 5, 11 & 13: CourseProvider (ChangeNotifier)
/// Single Source of Truth untuk daftar courses, status async (initial/loading/
/// success/error), dan shared favorites lintas screen.
///
/// Catatan arsitektur (Tahap 16):
/// - Tidak menyimpan BuildContext.
/// - Tidak memanggil rootBundle atau jsonDecode secara langsung.
/// - Selalu mengakses data melalui CourseRepository.
class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  CourseLoadState _loadState = CourseLoadState.initial;
  List<Course> _courses = const [];
  bool _isLoading = false;
  String? _error;
  bool _isDisposed = false;

  // Seed awal 2 favorit agar sesuai skenario Course Explorer v2 (5 course, 2 favorit)
  final Set<String> _favorites = {'MOB01', 'MOB03'};

  CourseLoadState get loadState => _loadState;
  List<Course> get courses => List.unmodifiable(_courses);
  bool get isLoading => _isLoading;
  String? get error => _error;
  Set<String> get favorites => Set.unmodifiable(_favorites);

  int get totalCourses => _courses.length;
  int get favoriteCount => _favorites.length;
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

  Future<void> loadCourses({bool simulateError = false}) async {
    _isLoading = true;
    _error = null;
    _loadState = CourseLoadState.loading;
    _safeNotifyListeners();

    try {
      final loaded = await repository.getCourses(simulateError: simulateError);
      _courses = loaded;
      _loadState = CourseLoadState.success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _loadState = CourseLoadState.error;
    } finally {
      _isLoading = false;
      _safeNotifyListeners();
    }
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
