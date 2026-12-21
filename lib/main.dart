import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'providers/course_provider.dart';
import 'repositories/course_repository.dart';
import 'screens/course_explorer_v2_shell.dart';
import 'services/course_api_service.dart';
import 'services/course_data_source.dart';
import 'services/course_local_service.dart';
import 'services/course_supabase_service.dart';

/// Tahap 9, 10 & 16: Entry point Course Data Manager.
/// Pemilihan data source aktif dilakukan HANYA di `main.dart`.
/// Screen, Provider, dan Repository tidak perlu diubah saat berpindah backend.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final CourseDataSource dataSource;
  if (AppConfig.dataSourceMode.toLowerCase() == 'supabase' &&
      AppConfig.hasSupabaseConfig) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabaseAnonKey,
    );
    dataSource = CourseSupabaseService();
  } else if (AppConfig.dataSourceMode.toLowerCase() == 'api') {
    dataSource = CourseApiService(AppConfig.apiBaseUrl);
  } else {
    dataSource = CourseLocalService();
  }

  final repository = CourseRepository(dataSource);

  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(repository)..loadCourses(),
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
      title: 'Course Data Manager',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const CourseExplorerV2Shell(),
    );
  }
}
