import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_view.dart';
import '../widgets/meal_card.dart';
import 'food_detail_screen.dart';

/// Screen 2: Katalog Kuliner dari REST API TheMealDB (List/Grid responsif).
class FoodCatalogScreen extends StatefulWidget {
  const FoodCatalogScreen({super.key});

  @override
  State<FoodCatalogScreen> createState() => _FoodCatalogScreenState();
}

class _FoodCatalogScreenState extends State<FoodCatalogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (val) => provider.searchMeals(val),
                  decoration: InputDecoration(
                    hintText: 'Cari menu kuliner...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              provider.searchMeals('');
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: () => provider.searchMeals(_searchController.text),
                child: const Text('Cari'),
              ),
            ],
          ),
        ),
        if (provider.categories.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Semua'),
                    selected: provider.selectedCategory == 'Semua',
                    onSelected: (_) => provider.selectCategory('Semua'),
                  ),
                ),
                ...provider.categories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat.name),
                      selected: provider.selectedCategory == cat.name,
                      onSelected: (_) => provider.selectCategory(cat.name),
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Expanded(
          child: _buildBody(context, provider),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, FoodProvider provider) {
    if (provider.isLoadingCatalog) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.catalogError != null) {
      return ErrorView(
        message: provider.catalogError!,
        onRetry: provider.loadCatalog,
      );
    }

    if (provider.meals.isEmpty) {
      return EmptyStateView(
        icon: Icons.no_meals,
        title: 'Kuliner tidak ditemukan',
        message: 'Coba kata kunci lain atau pilih kategori Semua.',
        actionLabel: 'Reset Pencarian',
        onAction: () {
          _searchController.clear();
          provider.selectCategory('Semua');
        },
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadCatalog,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          if (width >= 600) {
            final crossAxisCount = width >= 960 ? 3 : 2;
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.92,
              ),
              itemCount: provider.meals.length,
              itemBuilder: (context, index) {
                final meal = provider.meals[index];
                return MealCard(
                  meal: meal,
                  isGrid: true,
                  isSaved: provider.isMealSaved(meal.id),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FoodDetailScreen(meal: meal),
                    ),
                  ),
                );
              },
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: provider.meals.length,
            itemBuilder: (context, index) {
              final meal = provider.meals[index];
              return MealCard(
                meal: meal,
                isSaved: provider.isMealSaved(meal.id),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FoodDetailScreen(meal: meal),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
