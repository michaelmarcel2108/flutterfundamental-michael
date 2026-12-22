import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/saved_meal.dart';
import '../providers/food_provider.dart';
import 'saved_food_form_screen.dart';

/// Screen 5: Detail Kuliner Tersimpan (Edit & Delete dengan konfirmasi).
class SavedFoodDetailScreen extends StatelessWidget {
  final SavedMeal savedMeal;

  const SavedFoodDetailScreen({super.key, required this.savedMeal});

  Future<void> _confirmDelete(BuildContext context, SavedMeal item) async {
    if (item.id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan Kuliner'),
        content: Text(
          'Yakin ingin menghapus "${item.mealName}" dari daftar tersimpan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final provider = context.read<FoodProvider>();
    final ok = await provider.deleteSavedMeal(item.id!);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Catatan "${item.mealName}" berhasil dihapus.'
              : (provider.savedError ?? 'Gagal menghapus catatan.'),
        ),
      ),
    );

    if (ok) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final current = provider.savedMeals.firstWhere(
      (e) => e.id != null && e.id == savedMeal.id,
      orElse: () => savedMeal,
    );
    final theme = Theme.of(context);
    final isTried = current.status == 'tried';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kuliner Tersimpan'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            onPressed: provider.isSaving
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SavedFoodFormScreen(existing: current),
                      ),
                    );
                  },
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            tooltip: 'Hapus',
            onPressed: provider.isSaving
                ? null
                : () => _confirmDelete(context, current),
            icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: current.thumbnailUrl.isEmpty
                  ? Container(
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: const Icon(Icons.restaurant, size: 56),
                    )
                  : Image.network(
                      current.thumbnailUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: const Icon(Icons.restaurant_menu, size: 56),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            current.mealName,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Chip(
                label: Text(isTried ? 'Sudah Dicoba' : 'Wishlist'),
                backgroundColor: isTried
                    ? Colors.green.shade100
                    : Colors.amber.shade100,
              ),
              if (current.category.isNotEmpty)
                Chip(label: Text(current.category)),
              if (current.area.isNotEmpty) Chip(label: Text(current.area)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Rating: ', style: TextStyle(fontWeight: FontWeight.w600)),
              ...List.generate(
                5,
                (i) => Icon(
                  i < current.rating ? Icons.star : Icons.star_border,
                  color: Colors.amber.shade700,
                ),
              ),
              const SizedBox(width: 8),
              Text('${current.rating}/5'),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Catatan Pribadi',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    current.note.isEmpty
                        ? 'Belum ada catatan.'
                        : current.note,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: provider.isSaving
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  SavedFoodFormScreen(existing: current),
                            ),
                          );
                        },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Catatan'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: provider.isSaving
                      ? null
                      : () => _confirmDelete(context, current),
                  icon: Icon(Icons.delete_outline,
                      color: theme.colorScheme.error),
                  label: Text(
                    'Hapus',
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
