import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/constants/app_constants.dart';
import 'package:flutter_ui_fundamentals/main.dart';

void main() {
  testWidgets('MyApp opens Course Explorer (Tahap 15)', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.text('Course Explorer'), findsOneWidget);
    expect(find.text(studentName), findsWidgets);
    expect(find.textContaining(studentId), findsWidgets);
  });
}
