import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/models/course.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/screens/course_detail_screen.dart';
import 'package:flutter_ui_fundamentals/screens/course_explorer_v2_shell.dart';
import 'package:flutter_ui_fundamentals/screens/course_form_page.dart';
import 'package:flutter_ui_fundamentals/services/course_local_service.dart';
import 'package:provider/provider.dart';

const bool _capture = bool.fromEnvironment('CAPTURE_P7_SCREENSHOTS');
const String _fontDir =
    r'C:\Users\MIKE\develop\flutter_windows_3.41.6-stable\flutter\bin\cache\artifacts\material_fonts';
const String _outDir = 'screenshots/pertemuan7';

Future<void> _loadFonts() async {
  Future<void> loadFont(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final file = File('$_fontDir\\$f');
      if (file.existsSync()) {
        loader.addFont(
          Future.value(ByteData.sublistView(await file.readAsBytes())),
        );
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

Future<void> _save(WidgetTester tester, GlobalKey key, String name) async {
  await tester.pumpAndSettle();
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final img =
      await tester.runAsync<ui.Image>(() => boundary.toImage(pixelRatio: 2.0));
  final bytes = await tester.runAsync<ByteData?>(
    () => img!.toByteData(format: ui.ImageByteFormat.png),
  );
  Directory(_outDir).createSync(recursive: true);
  await tester.runAsync(
    () => File('$_outDir/$name').writeAsBytes(bytes!.buffer.asUint8List()),
  );
}

void main() {
  testWidgets(
    'Capture Pertemuan 7 Course Data Manager screenshots',
    (tester) async {
      final prev = debugDisableShadows;
      debugDisableShadows = false;
      try {
        await tester.runAsync(_loadFonts);
        final theme = ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
          fontFamily: 'Roboto',
        );

        final service = CourseLocalService(simulatedDelay: Duration.zero);
        final provider = CourseProvider(CourseRepository(service));

        // 1-2. Compact Home & Courses
        tester.view.physicalSize = const Size(400, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final k1 = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: k1,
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
        await _save(tester, k1, 'p7_home.png');

        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Courses'),
          ),
        );
        await _save(tester, k1, 'p7_courses.png');

        // 3. Create Course Form
        final kForm = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: kForm,
            child: ChangeNotifierProvider.value(
              value: provider,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                home: const CourseFormPage(),
              ),
            ),
          ),
        );
        await _save(tester, kForm, 'p7_form_create.png');

        // 4. Detail Page (Edit, Delete, Favorite)
        final kDetail = GlobalKey();
        const mob03 = Course(
          id: 3,
          code: 'MOB03',
          title: 'Flutter UI Fundamentals',
          credits: 3,
          status: 'active',
        );
        await tester.pumpWidget(
          RepaintBoundary(
            key: kDetail,
            child: ChangeNotifierProvider.value(
              value: provider,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                home: const CourseDetailScreen(course: mob03),
              ),
            ),
          ),
        );
        await _save(tester, kDetail, 'p7_detail_crud.png');

        // 5. ErrorView
        final errService = CourseLocalService(simulatedDelay: Duration.zero)
          ..simulateError = true;
        final errProvider = CourseProvider(CourseRepository(errService));
        final kErr = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: kErr,
            child: ChangeNotifierProvider.value(
              value: errProvider,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                home: const CourseExplorerV2Shell(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Courses'),
          ),
        );
        await _save(tester, kErr, 'p7_error_view.png');

        // 6. Empty State
        final emptyService = CourseLocalService(simulatedDelay: Duration.zero)
          ..simulateEmpty = true;
        final emptyProvider = CourseProvider(CourseRepository(emptyService));
        final kEmpty = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: kEmpty,
            child: ChangeNotifierProvider.value(
              value: emptyProvider,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: theme,
                home: const CourseExplorerV2Shell(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text('Courses'),
          ),
        );
        await _save(tester, kEmpty, 'p7_empty_state.png');

        // 7. Expanded Master-Detail (1024 x 768)
        tester.view.physicalSize = const Size(1024, 768);
        tester.view.devicePixelRatio = 1.0;
        final kExp = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: kExp,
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
        await _save(tester, kExp, 'p7_expanded_master_detail.png');
      } finally {
        debugDisableShadows = prev;
      }
    },
    skip: !_capture,
  );
}
