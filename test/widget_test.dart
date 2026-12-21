import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/constants/app_constants.dart';
import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/services/course_service.dart';
import 'package:provider/provider.dart';

class _FakeAssetBundle extends CachingAssetBundle {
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

void main() {
  testWidgets('MyApp opens Course Explorer v2 with Provider', (
    WidgetTester tester,
  ) async {
    final service = CourseService(
      bundle: _FakeAssetBundle(),
      simulatedDelay: Duration.zero,
    );
    final provider = CourseProvider(CourseRepository(service));

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Course Explorer v2'), findsOneWidget);
    expect(find.text(studentName), findsWidgets);
    expect(find.textContaining(studentId), findsWidgets);
  });
}
