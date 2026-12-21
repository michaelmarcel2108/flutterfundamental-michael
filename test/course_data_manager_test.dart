import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_ui_fundamentals/models/course.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/screens/course_explorer_v2_shell.dart';
import 'package:flutter_ui_fundamentals/services/course_api_service.dart';
import 'package:flutter_ui_fundamentals/services/course_local_service.dart';
import 'package:provider/provider.dart';

void main() {
  group('Pertemuan 7 - Course Model & CourseApiService (MockClient)', () {
    test('Course.fromJson applies default status planned when omitted', () {
      final course = Course.fromJson({
        'id': 9,
        'code': 'MOB09',
        'title': 'REST API',
        'credits': 3,
      });
      expect(course.id, 9);
      expect(course.status, 'planned');
      expect(course.toJson(), {
        'code': 'MOB09',
        'title': 'REST API',
        'credits': 3,
        'status': 'planned',
      });
    });

    test('CourseApiService GET, POST, PUT, DELETE succeed', () async {
      final client = MockClient((request) async {
        if (request.method == 'GET' && request.url.path == '/courses') {
          return http.Response(
            jsonEncode([
              {'id': 1, 'code': 'MOB01', 'title': 'Git & GitHub', 'credits': 2, 'status': 'done'},
              {'id': 2, 'code': 'MOB02', 'title': 'Dart Basics', 'credits': 2, 'status': 'active'},
            ]),
            200,
          );
        }
        if (request.method == 'POST' && request.url.path == '/courses') {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode({...body, 'id': 3}), 201);
        }
        if (request.method == 'PUT' && request.url.path == '/courses/3') {
          return http.Response('', 200);
        }
        if (request.method == 'DELETE' && request.url.path == '/courses/3') {
          return http.Response('', 204);
        }
        return http.Response('Not Found', 404);
      });

      final api = CourseApiService('https://example.test', client: client);
      final list = await api.getCourses();
      expect(list.length, 2);

      final created = await api.createCourse(
        const Course(code: 'MOB06', title: 'REST API', credits: 3, status: 'active'),
      );
      expect(created.id, 3);
      expect(created.code, 'MOB06');

      await api.updateCourse(
        3,
        created.copyWith(title: 'REST API Updated'),
      );
      await api.deleteCourse(3);
    });

    test('CourseApiService handles HTTP 404 and invalid JSON gracefully', () async {
      final client404 = MockClient((_) async => http.Response('Missing', 404));
      final api404 = CourseApiService('https://example.test', client: client404);
      expect(
        () => api404.getCourses(),
        throwsA(predicate((e) => e.toString().contains('HTTP 404'))),
      );

      final clientBadJson = MockClient((_) async => http.Response('not-json', 200));
      final apiBadJson = CourseApiService('https://example.test', client: clientBadJson);
      expect(
        () => apiBadJson.getCourses(),
        throwsA(predicate((e) => e.toString().contains('Format JSON'))),
      );
    });
  });

  group('Pertemuan 7 - CourseDataManager CRUD & States Widget Test', () {
    testWidgets('Create, Edit (read-only code), Delete & orphan favorite cleanup',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = CourseLocalService(simulatedDelay: Duration.zero);
      final provider = CourseProvider(CourseRepository(service));

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: CourseExplorerV2Shell()),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Tambah course baru (POST/INSERT)
      await tester.tap(find.byTooltip('Tambah Course'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Kode Course *'),
        'MOB06',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Course *'),
        'REST API & Supabase',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Jumlah SKS (Credits) *'),
        '3',
      );
      await tester.tap(find.text('Simpan Course Baru'));
      await tester.pumpAndSettle();
      expect(provider.totalCourses, 6);

      // Tunggu SnackBar selesai agar tidak menutupi item bawah
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // 2. Buka tab Courses -> buka MOB06 -> favoritkan -> Edit -> Hapus
      await tester.tap(
        find.descendant(of: find.byType(NavigationBar), matching: find.text('Courses')),
      );
      await tester.pumpAndSettle();
      final mob06 = find.text('REST API & Supabase');
      await tester.ensureVisible(mob06);
      await tester.pumpAndSettle();
      await tester.tap(mob06);
      await tester.pumpAndSettle();

      // Favoritkan MOB06
      await tester.ensureVisible(find.text('Tambahkan ke Favorit'));
      await tester.tap(find.text('Tambahkan ke Favorit'));
      await tester.pumpAndSettle();
      expect(provider.isFavorite('MOB06'), isTrue);

      // Edit MOB06 (code read-only)
      await tester.ensureVisible(find.text('Edit Course'));
      await tester.tap(find.text('Edit Course'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Judul Course *'),
        'REST API Lanjutan',
      );
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();
      expect(find.text('REST API Lanjutan'), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Hapus MOB06 -> AlertDialog -> favorit ikut dibersihkan
      await tester.ensureVisible(find.text('Hapus'));
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Course?'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(provider.totalCourses, 5);
      expect(provider.isFavorite('MOB06'), isFalse);
    });

    testWidgets('Empty state and ErrorView with Retry work cleanly', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final service = CourseLocalService(simulatedDelay: Duration.zero)
        ..simulateError = true;
      final provider = CourseProvider(CourseRepository(service));

      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: const MaterialApp(home: CourseExplorerV2Shell()),
        ),
      );
      await tester.pumpAndSettle();

      // ErrorView muncul
      expect(find.text('Gagal Memuat Data'), findsOneWidget);
      final retryBtn = find.text('Coba Lagi');
      await tester.ensureVisible(retryBtn);
      await tester.pumpAndSettle();

      // Switch ke empty state & retry
      service.simulateError = false;
      service.simulateEmpty = true;
      await tester.tap(retryBtn);
      await tester.pumpAndSettle();
      expect(find.text('Data course belum tersedia'), findsOneWidget);
    });
  });
}
