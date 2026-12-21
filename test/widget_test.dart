import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/constants/app_constants.dart';
import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/providers/course_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/course_repository.dart';
import 'package:flutter_ui_fundamentals/services/course_local_service.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('MyApp opens Course Data Manager with Provider', (
    WidgetTester tester,
  ) async {
    final provider = CourseProvider(
      CourseRepository(CourseLocalService(simulatedDelay: Duration.zero)),
    )..loadCourses();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Course Data Manager'), findsOneWidget);
    expect(find.text(studentName), findsWidgets);
    expect(find.textContaining(studentId), findsWidgets);
  });
}
