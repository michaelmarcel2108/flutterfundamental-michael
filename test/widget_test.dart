import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/constants/app_constants.dart';
import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/providers/food_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/food_repository.dart';
import 'package:flutter_ui_fundamentals/services/meal_api_service.dart';
import 'package:flutter_ui_fundamentals/services/saved_meal_local_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('MyApp opens FoodFinder with Provider', (
    WidgetTester tester,
  ) async {
    final mockApi = MealApiService(
      client: MockClient((request) async {
        if (request.url.path.endsWith('categories.php')) {
          return http.Response(jsonEncode({'categories': []}), 200);
        }
        return http.Response(jsonEncode({'meals': []}), 200);
      }),
    );

    final provider = FoodProvider(
      FoodRepository(
        mealApiService: mockApi,
        savedMealDataSource: SavedMealLocalService(simulatedDelay: Duration.zero),
      ),
    )..initialize();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FoodFinder'), findsOneWidget);
    expect(find.textContaining(studentName), findsWidgets);
    expect(find.textContaining(studentId), findsWidgets);
  });
}
