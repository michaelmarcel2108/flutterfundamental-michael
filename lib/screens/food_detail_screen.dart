import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal.dart';
import '../providers/food_provider.dart';
import 'saved_food_form_screen.dart';

/// Screen 3: Detail Kuliner dari REST API (menerima data Meal via constructor).
class FoodDetailScreen extends StatefulWidget {
  final Meal meal;

  const FoodDetailScreen({super.key, required this.meal});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  late Meal _meal;
  bool _isLoadingDetail = false;

  @override
  void initState() {
    super.initState();
    _meal = widget.meal;
    if (_meal.instructions.isEmpty || _meal.ingredients.isEmpty) {
      _loadFullDetail();
    }
  }

  Future<void> _loadFullDetail() async {
    setState(() => _isLoadingDetail = true);
    try {
      final detailed =
          await context.read<FoodProvider>().fetchMealDetail(_meal.id);
      if (!mounted) return;
      if (detailed != null) {
        setState(() => _meal = detailed);
      }
    } catch (_) {
      // Tetap tampilkan ringkasan awal jika lookup detail gagal
    } finally {
      if (mounted) {
        setState(() => _isLoadingDetail = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final saved = provider.getSavedMealByMealId(_meal.id);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_meal.name),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SavedFoodFormScreen(
                initialMeal: _meal,
                existing: saved,
              ),
            ),
          );
        },
        icon: Icon(saved != null ? Icons.edit : Icons.favorite_border),
        label: Text(saved != null ? 'Edit Catatan' : 'Simpan Favorit'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: _meal.thumbnailUrl.isEmpty
                ? Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.restaurant, size: 64),
                  )
                : Image.network(
                    _meal.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.restaurant_menu, size: 64),
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _meal.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (_meal.category.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.category, size: 16),
                        label: Text(_meal.category),
                      ),
                    if (_meal.area.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.public, size: 16),
                        label: Text(_meal.area),
                      ),
                    if (saved != null)
                      Chip(
                        avatar: Icon(
                          Icons.favorite,
                          size: 16,
                          color: theme.colorScheme.error,
                        ),
                        label: Text('Tersimpan (${saved.rating}/5)'),
                      ),
                  ],
                ),
                if (_isLoadingDetail) ...[
                  const SizedBox(height: 16),
                  const LinearProgressIndicator(),
                ],
                if (_meal.ingredients.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Bahan-Bahan',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _meal.ingredients
                        .map(
                          (ing) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(ing),
                          ),
                        )
                        .toList(),
                  ),
                ],
                if (_meal.instructions.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Cara Memasak / Deskripsi',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _meal.instructions,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
