import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/constants/app_constants.dart';
import 'package:flutter_ui_fundamentals/pages/tahap16_page.dart';

void main() {
  testWidgets('Kasus A–D fixed modes work without overflow on 360x800', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: Tahap16Page()));
    await tester.pumpAndSettle();

    // Kasus A: identitas terlihat & strategi Expanded/Flexible/Wrap aman
    expect(find.text(studentName), findsWidgets);
    await tester.tap(find.text('Flexible'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wrap'));
    await tester.pumpAndSettle();

    // Kasus B: Expanded & shrinkWrap aman
    await tester.tap(find.text('Kasus B'));
    await tester.pumpAndSettle();
    expect(find.text('Git & GitHub'), findsOneWidget);
    await tester.tap(find.text('Solusi: shrinkWrap'));
    await tester.pumpAndSettle();
    expect(find.text('Dart Fundamentals'), findsOneWidget);

    // Kasus C: simulasi keyboard dengan mode scroll tetap aman & bisa diakses
    await tester.tap(find.text('Kasus C'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keyboard Simulasi: OFF'));
    await tester.pumpAndSettle();
    expect(find.text('Simulasi Keyboard Virtual (260 dp)'), findsOneWidget);
    await tester.ensureVisible(find.text('Simpan Form'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Form'));
    await tester.pumpAndSettle();
    expect(
      find.text('Form berhasil disimpan dan tetap dapat diakses!'),
      findsOneWidget,
    );

    // Kasus D: guard mencegah double push
    await tester.tap(find.text('Kasus D'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buka Detail (Dengan Guard + Lock)'));
    await tester.pumpAndSettle();
    expect(find.text('Dibuka dengan Guard (1x Push Aman)'), findsOneWidget);
    await tester.tap(find.text('Kembali (Pop 1 Route)'));
    await tester.pumpAndSettle();
    expect(find.text('Total Route Pernah Di-push: 1'), findsOneWidget);
  });
}
