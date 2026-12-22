import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/error_view.dart';
import '../widgets/saved_meal_card.dart';
import 'saved_food_detail_screen.dart';
import 'saved_food_form_screen.dart';

/// Screen 4: Daftar Kuliner Tersimpan / Favorit dari Supabase Database.
class SavedFoodListScreen extends StatelessWidget {
  const SavedFoodListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final items = provider.filteredSavedMeals;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const SavedFoodFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Catat Kuliner'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'all', label: Text('Semua')),
                ButtonSegment(value: 'wishlist', label: Text('Wishlist')),
                ButtonSegment(value: 'tried', label: Text('Sudah Dicoba')),
              ],
              selected: {provider.savedStatusFilter},
              onSelectionChanged: (selection) {
                provider.setSavedStatusFilter(selection.first);
              },
            ),
          ),
          Expanded(
            child: _buildList(context, provider, items),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    FoodProvider provider,
    List items,
  ) {
    if (provider.isLoadingSaved) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.savedError != null && provider.savedMeals.isEmpty) {
      return ErrorView(
        message: provider.savedError!,
        onRetry: provider.loadSavedMeals,
      );
    }

    if (items.isEmpty) {
      return EmptyStateView(
        icon: Icons.bookmark_add_outlined,
        title: 'Belum ada kuliner tersimpan',
        message:
            'Simpan kuliner favorit dari katalog API atau tekan tombol Catat Kuliner.',
        actionLabel: 'Tambah Catatan',
        onAction: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const SavedFoodFormScreen(),
            ),
          );
        },
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadSavedMeals,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final saved = items[index];
          return SavedMealCard(
            savedMeal: saved,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SavedFoodDetailScreen(savedMeal: saved),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
