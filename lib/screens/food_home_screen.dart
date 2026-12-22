import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../models/meal.dart';
import '../providers/food_provider.dart';
import '../widgets/identity_banner.dart';
import '../widgets/meal_card.dart';
import 'food_detail_screen.dart';
import 'saved_food_form_screen.dart';

/// Screen 1: Home / Dashboard FoodFinder.
class FoodHomeScreen extends StatefulWidget {
  final VoidCallback onOpenCatalog;
  final VoidCallback onOpenSaved;

  const FoodHomeScreen({
    super.key,
    required this.onOpenCatalog,
    required this.onOpenSaved,
  });

  @override
  State<FoodHomeScreen> createState() => _FoodHomeScreenState();
}

class _FoodHomeScreenState extends State<FoodHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _runQuickSearch(BuildContext context) {
    final query = _searchController.text.trim();
    context.read<FoodProvider>().searchMeals(query);
    widget.onOpenCatalog();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final theme = Theme.of(context);
    final recommended = provider.meals.take(4).toList();

    return RefreshIndicator(
      onRefresh: provider.initialize,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const IdentityBanner(
            title: 'FoodFinder — Eksplorasi & Catatan Kuliner',
            subtitle: '$studentName ($studentId) • Kelas TRPL',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _runQuickSearch(context),
                  decoration: const InputDecoration(
                    hintText: 'Cari resep/kuliner (mis. Chicken, Pasta)...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () => _runQuickSearch(context),
                child: const Text('Cari'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              final cards = [
                _StatCard(
                  label: 'Katalog API',
                  value: '${provider.meals.length}',
                  icon: Icons.restaurant_menu,
                  color: theme.colorScheme.primaryContainer,
                  onTap: widget.onOpenCatalog,
                ),
                _StatCard(
                  label: 'Tersimpan',
                  value: '${provider.savedMeals.length}',
                  icon: Icons.favorite,
                  color: theme.colorScheme.secondaryContainer,
                  onTap: widget.onOpenSaved,
                ),
                _StatCard(
                  label: 'Wishlist',
                  value: '${provider.wishlistCount}',
                  icon: Icons.bookmark_border,
                  color: Colors.amber.shade100,
                  onTap: widget.onOpenSaved,
                ),
                _StatCard(
                  label: 'Sudah Dicoba',
                  value: '${provider.triedCount}',
                  icon: Icons.check_circle_outline,
                  color: Colors.green.shade100,
                  onTap: widget.onOpenSaved,
                ),
              ];
              return GridView.count(
                crossAxisCount: isWide ? 4 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: isWide ? 1.5 : 1.75,
                children: cards,
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Kategori Populer',
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.onOpenCatalog,
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (provider.categories.isEmpty && provider.isLoadingCatalog)
            const LinearProgressIndicator()
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: provider.categories.take(8).map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: const Icon(Icons.local_dining, size: 16),
                      label: Text(cat.name),
                      onPressed: () {
                        context.read<FoodProvider>().selectCategory(cat.name);
                        widget.onOpenCatalog();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Rekomendasi Kuliner',
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SavedFoodFormScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Catat Manual'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (provider.isLoadingCatalog && recommended.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.catalogError != null && recommended.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(provider.catalogError!),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: provider.loadCatalog,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...recommended.map(
              (Meal meal) => MealCard(
                meal: meal,
                isSaved: provider.isMealSaved(meal.id),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FoodDetailScreen(meal: meal),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: color,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 22),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
