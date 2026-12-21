import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/pages/tahap15_page.dart';

const bool _capture = bool.fromEnvironment('CAPTURE_SCREENSHOTS');
const String _fontDir =
    r'C:\Users\MIKE\develop\flutter_windows_3.41.6-stable\flutter\bin\cache\artifacts\material_fonts';
const String _outputDir = 'screenshots/tahap15';

Future<void> _loadRealFonts() async {
  Future<void> loadFont(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final fileName in files) {
      final file = File('$_fontDir\\$fileName');
      if (file.existsSync()) {
        final bytes = await file.readAsBytes();
        loader.addFont(Future.value(ByteData.sublistView(bytes)));
      }
    }
    await loader.load();
  }

  await loadFont('Roboto', [
    'roboto-regular.ttf',
    'roboto-medium.ttf',
    'roboto-bold.ttf',
    'roboto-italic.ttf',
  ]);
  await loadFont('MaterialIcons', ['materialicons-regular.otf']);
}

Future<void> _saveScreenshot(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String fileName,
) async {
  await tester.pumpAndSettle();
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ui.Image? image = await tester.runAsync<ui.Image>(
    () => boundary.toImage(pixelRatio: 2.0),
  );
  final ByteData? byteData = await tester.runAsync<ByteData?>(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  final outDir = Directory(_outputDir);
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }
  final outFile = File('${outDir.path}/$fileName');
  await tester.runAsync(
    () => outFile.writeAsBytes(byteData!.buffer.asUint8List()),
  );
}

void main() {
  testWidgets(
    'Capture Tahap 15 screenshots (Compact & Expanded)',
    (WidgetTester tester) async {
      final prevDisableShadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        await tester.runAsync(_loadRealFonts);

        final theme = ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          fontFamily: 'Roboto',
        );

        // ================================================================
        // 1. COMPACT (400 x 800)
        // ================================================================
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final compactKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: compactKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: const Tahap15Page(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _saveScreenshot(tester, compactKey, 'compact_home.png');

        // Compact - Courses Tab (1 Kolom List)
        await tester.tap(find.byIcon(Icons.menu_book_outlined));
        await _saveScreenshot(tester, compactKey, 'compact_courses.png');

        // Compact - Detail Page (MOB03)
        await tester.tap(find.text('Flutter UI Fundamentals').first);
        await _saveScreenshot(tester, compactKey, 'compact_detail.png');

        // Kembali dari Detail Page & ke Profile Tab (Feedback Form)
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.person_outline));
        await _saveScreenshot(tester, compactKey, 'compact_profile_feedback.png');

        // ================================================================
        // 2. EXPANDED (1024 x 768)
        // ================================================================
        tester.view.physicalSize = const Size(1024, 768);
        tester.view.devicePixelRatio = 1.0;

        final expandedKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: expandedKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              home: const Tahap15Page(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await _saveScreenshot(tester, expandedKey, 'expanded_home.png');

        // Expanded - Courses Tab (NavigationRail + Master-Detail)
        await tester.tap(find.byIcon(Icons.menu_book_outlined));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Flutter UI Fundamentals').first);
        await _saveScreenshot(
          tester,
          expandedKey,
          'expanded_courses_master_detail.png',
        );
      } finally {
        debugDisableShadows = prevDisableShadows;
      }
    },
    skip: !_capture,
  );
}
