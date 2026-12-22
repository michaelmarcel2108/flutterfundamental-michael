import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_ui_fundamentals/constants/app_constants.dart';
import 'package:flutter_ui_fundamentals/main.dart';
import 'package:flutter_ui_fundamentals/models/meal.dart';
import 'package:flutter_ui_fundamentals/models/saved_meal.dart';
import 'package:flutter_ui_fundamentals/providers/food_provider.dart';
import 'package:flutter_ui_fundamentals/repositories/food_repository.dart';
import 'package:flutter_ui_fundamentals/services/meal_api_service.dart';
import 'package:flutter_ui_fundamentals/services/saved_meal_local_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

MealApiService _mockMealApi({bool fail = false, bool empty = false}) {
  final client = MockClient((request) async {
    if (fail) {
      return http.Response('Not Found', 404);
    }
    if (request.url.path.endsWith('categories.php')) {
      return http.Response(
        jsonEncode({
          'categories': [
            {
              'idCategory': '1',
              'strCategory': 'Chicken',
              'strCategoryThumb': '',
              'strCategoryDescription': 'Chicken dishes',
            },
          ],
        }),
        200,
      );
    }
    if (request.url.path.endsWith('lookup.php')) {
      return http.Response(
        jsonEncode({
          'meals': [
            {
              'idMeal': '52772',
              'strMeal': 'Teriyaki Chicken Casserole',
              'strCategory': 'Chicken',
              'strArea': 'Japanese',
              'strInstructions': 'Bake chicken with teriyaki sauce.',
              'strMealThumb': '',
              'strIngredient1': 'Chicken',
              'strMeasure1': '500g',
            },
          ],
        }),
        200,
      );
    }
    return http.Response(
      jsonEncode({
        'meals': empty
            ? null
            : [
                {
                  'idMeal': '52772',
                  'strMeal': 'Teriyaki Chicken Casserole',
                  'strCategory': 'Chicken',
                  'strArea': 'Japanese',
                  'strInstructions': 'Bake chicken with teriyaki sauce.',
                  'strMealThumb': '',
                  'strIngredient1': 'Chicken',
                  'strMeasure1': '500g',
                },
                {
                  'idMeal': '52773',
                  'strMeal': 'Honey Balsamic Chicken',
                  'strCategory': 'Chicken',
                  'strArea': 'American',
                  'strInstructions': 'Cook chicken in skillet.',
                  'strMealThumb': '',
                  'strIngredient1': 'Chicken',
                  'strMeasure1': '400g',
                },
              ],
      }),
      200,
    );
  });

  return MealApiService(client: client);
}

void main() {
  group('FoodFinder Models & MealApiService', () {
    test('Meal.fromJson parses ingredients and metadata', () {
      final meal = Meal.fromJson({
        'idMeal': '101',
        'strMeal': 'Nasi Goreng',
        'strCategory': 'Rice',
        'strArea': 'Indonesian',
        'strInstructions': 'Fry rice with spices.',
        'strIngredient1': 'Rice',
        'strMeasure1': '2 cups',
        'strIngredient2': '',
      });

      expect(meal.id, '101');
      expect(meal.name, 'Nasi Goreng');
      expect(meal.ingredients, ['2 cups Rice']);
    });

    test('SavedMeal.fromJson & toJson round-trip', () {
      final saved = SavedMeal.fromJson({
        'id': 7,
        'student_id': studentId,
        'meal_id': '101',
        'meal_name': 'Nasi Goreng',
        'category': 'Rice',
        'area': 'Indonesian',
        'thumbnail_url': '',
        'rating': 5,
        'note': 'Enak sekali',
        'status': 'tried',
      });

      expect(saved.id, 7);
      expect(saved.toJson()['meal_name'], 'Nasi Goreng');
      expect(saved.toJson()['status'], 'tried');
    });

    test('MealApiService throws friendly error on HTTP 404', () async {
      final service = _mockMealApi(fail: true);
      expect(
        () => service.searchMeals('chicken'),
        throwsA(isA<Exception>()),
      );
    });
  });

  group('FoodFinder UI, Responsive & CRUD Flow', () {
    testWidgets('Compact layout shows NavigationBar and full CRUD flow works', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(400, 840);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final provider = FoodProvider(
        FoodRepository(
          mealApiService: _mockMealApi(),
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

      // Compact uses NavigationBar and displays student identity
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.textContaining(studentName), findsWidgets);
      expect(find.textContaining(studentId), findsWidgets);

      // Navigate to Katalog tab
      await tester.tap(find.text('Katalog'));
      await tester.pumpAndSettle();
      expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);

      // Open Detail of Honey Balsamic Chicken (not yet saved)
      await tester.tap(find.text('Honey Balsamic Chicken'));
      await tester.pumpAndSettle();
      expect(find.text('Simpan Favorit'), findsOneWidget);

      // Open Create Form & test validation
      await tester.tap(find.text('Simpan Favorit'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan ke Database'));
      await tester.pumpAndSettle();
      expect(find.text('Catatan tidak boleh kosong'), findsOneWidget);

      // Fill note and save
      await tester.enterText(
        find.byType(TextFormField).last,
        'Cocok untuk makan siang.',
      );
      await tester.tap(find.text('Simpan ke Database'));
      await tester.pumpAndSettle();
      expect(provider.savedMeals.length, 3);

      // Back to shell & open Tersimpan tab
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tersimpan'));
      await tester.pumpAndSettle();
      expect(find.text('Honey Balsamic Chicken'), findsOneWidget);

      // Open Saved Detail -> Delete with confirmation dialog
      await tester.tap(find.text('Honey Balsamic Chicken'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(find.text('Hapus Catatan Kuliner'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await tester.pumpAndSettle();
      expect(provider.savedMeals.length, 2);
    });

    testWidgets('Wide layout (>= 600dp) shows NavigationRail and GridView', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(900, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final provider = FoodProvider(
        FoodRepository(
          mealApiService: _mockMealApi(),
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

      expect(find.byType(NavigationRail), findsOneWidget);
      await tester.tap(find.text('Katalog'));
      await tester.pumpAndSettle();
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('Error state displays ErrorView when API fails', (
      WidgetTester tester,
    ) async {
      final provider = FoodProvider(
        FoodRepository(
          mealApiService: _mockMealApi(fail: true),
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

      await tester.tap(find.text('Katalog'));
      await tester.pumpAndSettle();
      expect(find.text('Coba Lagi'), findsOneWidget);
    });
  });
}
