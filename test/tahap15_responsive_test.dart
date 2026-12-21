import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/constants/app_constants.dart';
import 'package:flutter_ui_fundamentals/pages/tahap15_page.dart';

void main() {
  group('Tahap 15 Responsive Course Explorer Tests', () {
    testWidgets('60. Uji Ukuran Layar Compact (360 x 800 dp) semua tab', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(home: Tahap15Page()),
      );
      await tester.pumpAndSettle();

      // AppBar & identitas mahasiswa terlihat di Home
      expect(find.text('Course Explorer'), findsOneWidget);
      expect(find.text(studentName), findsWidgets);
      expect(find.textContaining(studentId), findsWidgets);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Tab Courses: 1 kolom list & identitas tetap terlihat
      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('Daftar Kursus (1 Kolom)'), findsOneWidget);
      expect(find.text(studentName), findsWidgets);
      expect(find.textContaining(studentId), findsWidgets);

      // Buka Detail Page lewat tap kursus
      await tester.tap(find.text('Git & GitHub').first);
      await tester.pumpAndSettle();
      expect(find.text('Detail: MOB01'), findsOneWidget);
      expect(find.text(studentName), findsWidgets);
      expect(find.text('1. Version Control Basics'), findsOneWidget);

      // Toggle favorite di detail page & kembali
      await tester.tap(find.byTooltip('Hapus Favorit'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      final backBtn = find.text('Kembali');
      await tester.ensureVisible(backBtn);
      await tester.pumpAndSettle();
      await tester.tap(backBtn);
      await tester.pumpAndSettle();
      expect(find.text('1 Favorit'), findsOneWidget);

      // Tab Profile: validasi form & dialog konfirmasi
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();
      expect(find.text(studentName), findsWidgets);

      final submitBtn = find.text('Kirim Feedback (Validasi & Dialog)');
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();
      expect(find.text('Komentar wajib diisi!'), findsOneWidget);

      // Isi komentar valid, tunggu SnackBar error hilang, submit -> AlertDialog muncul -> konfirmasi -> SnackBar
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Ulasan / Komentar *'),
        'Aplikasi responsif sangat membantu praktikum!',
      );
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();
      expect(find.text('Kirim Feedback Praktikum?'), findsOneWidget);

      await tester.tap(find.text('Ya, Kirim'));
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();
      expect(find.text('Feedback berhasil dikirim dan divalidasi!'), findsOneWidget);
      expect(
        find.text('Feedback Terakhir Tersimpan (Validasi Sukses)'),
        findsOneWidget,
      );
    });

    testWidgets('Uji Ukuran Layar Medium (700 x 900 dp)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(700, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(home: Tahap15Page()),
      );
      await tester.pumpAndSettle();

      // Medium menggunakan NavigationBar & Grid 2 kolom
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('Grid 2 Kolom'), findsOneWidget);
      expect(find.text(studentName), findsWidgets);
    });

    testWidgets('60. Uji Ukuran Layar Expanded Minimum (840 x 700 dp)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(840, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(home: Tahap15Page()),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('Master View'), findsOneWidget);
      expect(find.textContaining('Panel Expanded'), findsOneWidget);
      expect(find.text(studentName), findsWidgets);
    });

    testWidgets('60. Uji Ukuran Layar Expanded (1024 x 768 dp)', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(home: Tahap15Page()),
      );
      await tester.pumpAndSettle();

      expect(find.text(studentName), findsWidgets);
      expect(find.textContaining(studentId), findsWidgets);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byIcon(Icons.menu_book_outlined));
      await tester.pumpAndSettle();
      expect(find.textContaining('Master View'), findsOneWidget);
      expect(find.textContaining('Panel Expanded'), findsOneWidget);

      // Tap kursus lain untuk memperbarui panel detail kanan
      await tester.tap(find.text('Flutter UI Fundamentals').first);
      await tester.pumpAndSettle();
      expect(find.text('MOB03'), findsWidgets);
      expect(find.text('Beban Perkuliahan: 3 SKS  •  TRPL Undiksha'), findsOneWidget);
    });
  });
}
