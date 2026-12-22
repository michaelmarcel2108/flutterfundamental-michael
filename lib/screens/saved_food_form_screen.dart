import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../models/meal.dart';
import '../models/saved_meal.dart';
import '../providers/food_provider.dart';

/// Screen 6: Form Create / Edit Kuliner Tersimpan (validasi + isSaving lock).
class SavedFoodFormScreen extends StatefulWidget {
  final Meal? initialMeal;
  final SavedMeal? existing;

  const SavedFoodFormScreen({
    super.key,
    this.initialMeal,
    this.existing,
  });

  bool get isEdit => existing != null;

  @override
  State<SavedFoodFormScreen> createState() => _SavedFoodFormScreenState();
}

class _SavedFoodFormScreenState extends State<SavedFoodFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _categoryController;
  late final TextEditingController _areaController;
  late final TextEditingController _noteController;
  late int _rating;
  late String _status;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final meal = widget.initialMeal;

    _nameController = TextEditingController(
      text: existing?.mealName ?? meal?.name ?? '',
    );
    _categoryController = TextEditingController(
      text: existing?.category ?? meal?.category ?? '',
    );
    _areaController = TextEditingController(
      text: existing?.area ?? meal?.area ?? '',
    );
    _noteController = TextEditingController(
      text: existing?.note ?? '',
    );
    _rating = existing?.rating ?? 5;
    _status = existing?.status ?? 'wishlist';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _areaController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = context.read<FoodProvider>();
    if (provider.isSaving) return;

    final existing = widget.existing;
    final meal = widget.initialMeal;
    final mealId = existing?.mealId ??
        meal?.id ??
        'manual-${DateTime.now().millisecondsSinceEpoch}';

    final payload = SavedMeal(
      id: existing?.id,
      studentId: existing?.studentId ?? studentId,
      mealId: mealId,
      mealName: _nameController.text.trim(),
      category: _categoryController.text.trim(),
      area: _areaController.text.trim(),
      thumbnailUrl: existing?.thumbnailUrl ?? meal?.thumbnailUrl ?? '',
      rating: _rating,
      note: _noteController.text.trim(),
      status: _status,
      createdAt: existing?.createdAt,
    );

    final ok = widget.isEdit && existing?.id != null
        ? await provider.updateSavedMeal(existing!.id!, payload)
        : await provider.saveMeal(payload);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? (widget.isEdit
                  ? 'Catatan kuliner berhasil diperbarui.'
                  : 'Kuliner berhasil disimpan ke database.')
              : (provider.savedError ?? 'Gagal menyimpan data kuliner.'),
        ),
      ),
    );

    if (ok) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<FoodProvider>().isSaving;
    final isNameLocked = widget.isEdit || widget.initialMeal != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEdit ? 'Edit Catatan Kuliner' : 'Simpan Kuliner'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              readOnly: isNameLocked,
              decoration: InputDecoration(
                labelText: 'Nama Kuliner *',
                border: const OutlineInputBorder(),
                helperText: isNameLocked
                    ? 'Nama kuliner terkunci sesuai item katalog.'
                    : null,
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Nama kuliner wajib diisi';
                }
                if (val.trim().length < 3) {
                  return 'Nama kuliner minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      hintText: 'mis. Chicken, Dessert',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _areaController,
                    decoration: const InputDecoration(
                      labelText: 'Asal / Daerah',
                      hintText: 'mis. Japanese, Italian',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status Kuliner',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'wishlist', child: Text('Wishlist')),
                DropdownMenuItem(value: 'tried', child: Text('Sudah Dicoba')),
              ],
              onChanged: isSaving
                  ? null
                  : (val) {
                      if (val != null) setState(() => _status = val);
                    },
            ),
            const SizedBox(height: 16),
            Text(
              'Rating: $_rating / 5',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Row(
              children: List.generate(5, (index) {
                final star = index + 1;
                return IconButton(
                  onPressed: isSaving
                      ? null
                      : () => setState(() => _rating = star),
                  icon: Icon(
                    star <= _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber.shade700,
                    size: 30,
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Catatan / Review *',
                hintText: 'Tulis rasa, tempat rekomendasi, atau bahan tambahan...',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Catatan tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: isSaving ? null : _submit,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                isSaving
                    ? 'Menyimpan...'
                    : (widget.isEdit ? 'Simpan Perubahan' : 'Simpan ke Database'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
