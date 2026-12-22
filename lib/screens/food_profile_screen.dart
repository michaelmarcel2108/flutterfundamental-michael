import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/app_config.dart';
import '../constants/app_constants.dart';
import '../providers/food_provider.dart';

/// Screen 7: Profile / About Mahasiswa & Informasi Arsitektur FoodFinder.
class FoodProfileScreen extends StatelessWidget {
  const FoodProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    'MM',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        studentName,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('NIM: $studentId • Kelas TRPL'),
                      Text(
                        'Project UTS Pemrograman Mobile',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              const ListTile(
                leading: Icon(Icons.api),
                title: Text('REST API Katalog'),
                subtitle: Text('TheMealDB (https://www.themealdb.com/api/json/v1/1)'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.storage),
                title: const Text('Backend Database'),
                subtitle: Text(AppConfig.activeBackendLabel),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.layers),
                title: Text('Arsitektur Aplikasi'),
                subtitle: Text(
                  'UI -> FoodProvider -> FoodRepository -> MealApiService & SavedMealDataSource',
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.analytics_outlined),
                title: const Text('Ringkasan Data Sesi'),
                subtitle: Text(
                  '${provider.meals.length} menu katalog API • ${provider.savedMeals.length} catatan tersimpan',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
