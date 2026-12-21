import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/constants/app_constants.dart';
import 'package:flutter_ui_fundamentals/models/course.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/screens/course_explorer_v2_shell.dart';
import 'package:flutter_ui_fundamentals/screens/state_lab_screen.dart';
import 'package:flutter_ui_fundamentals/services/course_local_service.dart';
import 'package:provider/provider.dart';

CourseProvider _buildProvider({bool simulateError = false}) {
  final service = CourseLocalService(simulatedDelay: Duration.zero)
    ..simulateError = simulateError;
  return CourseProvider(CourseRepository(service));
}

void main() {
  group('Pertemuan 6 Unit Tests (Model, Repository, Provider)', () {
    test('Course.fromJson parses valid JSON properly', () {
      final course = Course.fromJson({
        'id': 5,
        'code': 'MOB05',
        'title': 'State Management',
        'credits': 3,
        'status': 'active',
      });

      expect(course.id, 5);
      expect(course.code, 'MOB05');
      expect(course.title, 'State Management');
      expect(course.credits, 3);
      expect(course.status, 'active');
      expect(course.statusLabel, 'Aktif');
    });

    test('CourseProvider handles load success, error, and favorites', () async {
      final service = CourseLocalService(simulatedDelay: Duration.zero);
      final provider = CourseProvider(CourseRepository(service));
      expect(provider.loadState, CourseLoadState.initial);

      await provider.loadCourses();
      expect(provider.loadState, CourseLoadState.success);
      expect(provider.totalCourses, 5);
      expect(provider.favoriteCount, 2);
      expect(provider.totalCredits, 12);

      provider.toggleFavorite('MOB02');
      expect(provider.isFavorite('MOB02'), isTrue);
      expect(provider.favoriteCount, 3);

      service.simulateError = true;
      await provider.loadCourses();
      expect(provider.loadState, CourseLoadState.error);
      expect(provider.error, isNotNull);
    });
  });

  group('Pertemuan 6 Widget Tests (Course Data Manager & State Lab)', () {
    testWidgets('Shared favorites stay consistent across Home, Detail, Favorites',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final provider = _buildProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: CourseExplorerV2Shell()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Course Data Manager'), findsOneWidget);
      expect(find.text(studentName), findsWidgets);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('2'), findsWidgets);
      expect(find.byType(NavigationBar), findsOneWidget);

      // Buka detail MOB02 & toggle favorit -> jadi 3
      final dartCard = find.text('Dart Fundamentals').first;
      await tester.ensureVisible(dartCard);
      await tester.pumpAndSettle();
      await tester.tap(dartCard);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambahkan ke Favorit'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus dari Favorit'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(provider.favoriteCount, 3);

      // Cek tab Favorites berisi MOB02
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Favorites'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Kursus Favorit (3)'), findsOneWidget);
      expect(find.text('Dart Fundamentals'), findsOneWidget);
    });

    testWidgets('Expanded layout shows NavigationRail and Master-Detail', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final provider = _buildProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: CourseExplorerV2Shell()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      expect(find.text('Detail Kursus (Panel Expanded)'), findsOneWidget);
      expect(find.text(studentName), findsWidgets);
    });

    testWidgets('StateLabScreen covers T1-T3, T4-T5, T7, Debug without overflow',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final provider = _buildProvider();
      await provider.loadCourses();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: StateLabScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Local State'), findsWidgets);

      await tester.tap(find.text('T4-T5'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tambah'));
      await tester.pumpAndSettle();
      expect(find.text('Jumlah Favorit Simulasi: 1'), findsOneWidget);

      await tester.tap(find.text('T7'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Toggle MOB02 via context.read()'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Jumlah Favorit Saat Ini: 3'), findsOneWidget);

      await tester.tap(find.text('Debug'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.text('Simulasi Context Di Atas Provider'),
      );
      await tester.tap(find.text('Simulasi Context Di Atas Provider'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('ProviderNotFoundException'),
        findsWidgets,
      );
    });
  });
}
