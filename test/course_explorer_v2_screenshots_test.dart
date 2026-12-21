import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/screens/course_explorer_v2_shell.dart';
import 'package:flutter_ui_fundamentals/screens/state_lab_screen.dart';
import 'package:flutter_ui_fundamentals/services/course_service.dart';
import 'package:provider/provider.dart';

const bool _capture = bool.fromEnvironment('CAPTURE_V2_SCREENSHOTS');
const String _fontDir =
    r'C:\Users\MIKE\develop\flutter_windows_3.41.6-stable\flutter\bin\cache\artifacts\material_fonts';
const String _outputDir = 'screenshots/pertemuan6';

class _ScreenshotAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => throw UnimplementedError();

  @override
  Future<String> loadString(String key, {bool cache = true}) async => '''
{
  "courses": [
    {"code": "MOB01", "title": "Git & GitHub", "credits": 2, "status": "done"},
    {"code": "MOB02", "title": "Dart Fundamentals", "credits": 2, "status": "done"},
    {"code": "MOB03", "title": "Flutter UI Fundamentals", "credits": 3, "status": "active"},
    {"code": "MOB04", "title": "Navigation", "credits": 2, "status": "planned"},
    {"code": "MOB05", "title": "State Management", "credits": 3, "status": "planned"}
  ]
}
''';
}

Future<void> _loadFonts() async {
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
  ]);
  await loadFont('MaterialIcons', ['materialicons-regular.otf']);
}

Future<void> _savePng(
  WidgetTester tester,
  GlobalKey key,
  String name,
) async {
  await tester.pumpAndSettle();
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final ui.Image? image =
      await tester.runAsync<ui.Image>(() => boundary.toImage(pixelRatio: 2.0));
  final ByteData? bytes = await tester.runAsync<ByteData?>(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  final outDir = Directory(_outputDir);
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }
  await tester.runAsync(
    () => File('${outDir.path}/$name').writeAsBytes(bytes!.buffer.asUint8List()),
  );
}

void main() {
  testWidgets(
    'Capture Course Explorer v2 screenshots',
    (WidgetTester tester) async {
      final prevShadows = debugDisableShadows;
      debugDisableShadows = false;
      try {
        await tester.runAsync(_loadFonts);

        final theme = ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          fontFamily: 'Roboto',
        );

        final service = CourseService(
          bundle: _ScreenshotAssetBundle(),
          simulatedDelay: Duration.zero,
        );
        final provider = CourseProvider(CourseRepository(service));

        // 1. Compact (400 x 800)
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final compactKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: compactKey,
            child: ChangeNotifierProvider.value(
              value: provider,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                home: const CourseExplorerV2Shell(),
              ),
            ),
          ),
        );
        await _savePng(tester, compactKey, 'v2_compact_home.png');

        await tester.tap(find.byIcon(Icons.menu_book_outlined));
        await _savePng(tester, compactKey, 'v2_compact_courses.png');

        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Favorites'),
          ),
        );
        await _savePng(tester, compactKey, 'v2_compact_favorites.png');

        // 2. Expanded (1024 x 768)
        tester.view.physicalSize = const Size(1024, 768);
        tester.view.devicePixelRatio = 1.0;
        final expandedKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: expandedKey,
            child: ChangeNotifierProvider.value(
              value: provider,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                home: const CourseExplorerV2Shell(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(Icons.menu_book_outlined));
        await _savePng(tester, expandedKey, 'v2_expanded_master_detail.png');

        // 3. State Lab (Compact 400 x 800)
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        final labKey = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: labKey,
            child: ChangeNotifierProvider.value(
              value: provider,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                home: const StateLabScreen(),
              ),
            ),
          ),
        );
        await _savePng(tester, labKey, 'v2_state_lab.png');
      } finally {
        debugDisableShadows = prevShadows;
      }
    },
    skip: !_capture,
  );
}
