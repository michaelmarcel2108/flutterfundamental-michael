import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'providers/food_provider.dart';
import 'repositories/food_repository.dart';
import 'screens/food_finder_shell.dart';
import 'services/meal_api_service.dart';
import 'services/saved_meal_data_source.dart';
import 'services/saved_meal_local_service.dart';
import 'services/saved_meal_supabase_service.dart';

/// Entry point Project UTS: FoodFinder.
/// Pemilihan data source aktif dilakukan HANYA di `main.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final SavedMealDataSource savedDataSource;
  if (AppConfig.dataSourceMode.toLowerCase() == 'supabase' &&
      AppConfig.hasSupabaseConfig) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    savedDataSource = SavedMealSupabaseService();
  } else {
    savedDataSource = SavedMealLocalService();
  }

  final repository = FoodRepository(
    mealApiService: MealApiService(),
    savedMealDataSource: savedDataSource,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => FoodProvider(repository)..initialize(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoodFinder — Project UTS',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepOrange,
      ),
      home: const FoodFinderShell(),
    );
  }
}
