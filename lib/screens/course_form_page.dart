import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/identity_banner.dart';

/// Tahap 6, 7, 13 & 14: Form Tambah / Edit Course (Create & Update).
/// - Saat mode Edit, field `code` bersifat read-only karena dipakai sebagai kunci favorites.
/// - Validasi field wajib tidak kosong dan `credits` berupa angka 1-12.
/// - Guard submit ganda melalui flag `provider.isSaving`.
/// - Memeriksa `context.mounted` setelah `await` sebelum SnackBar / Navigator.pop().
class CourseFormPage extends StatefulWidget {
  final Course? initialCourse;

  const CourseFormPage({super.key, this.initialCourse});

  bool get isEditing => initialCourse != null;

  @override
  State<CourseFormPage> createState() => _CourseFormPageState();
}

class _CourseFormPageState extends State<CourseFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _codeController;
  late final TextEditingController _titleController;
  late final TextEditingController _creditsController;
  late String _status;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialCourse;
    _codeController = TextEditingController(text: initial?.code ?? '');
    _titleController = TextEditingController(text: initial?.title ?? '');
    _creditsController = TextEditingController(
      text: initial != null ? '${initial.credits}' : '3',
    );
    _status = initial?.status ?? 'planned';
  }

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _creditsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<CourseProvider>();
    if (provider.isSaving) return;

    final course = Course(
      id: widget.initialCourse?.id,
      code: _codeController.text.trim().toUpperCase(),
      title: _titleController.text.trim(),
      credits: int.parse(_creditsController.text.trim()),
      status: _status,
    );

    try {
      if (widget.isEditing) {
        await provider.updateCourse(widget.initialCourse!.id!, course);
      } else {
        await provider.createCourse(course);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Course ${course.code} berhasil diperbarui.'
                : 'Course ${course.code} berhasil ditambahkan.',
          ),
          backgroundColor: Colors.teal.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context, course);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.watch<CourseProvider>().isSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Course' : 'Tambah Course'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IdentityBanner(
              title: widget.isEditing
                  ? 'Form Update Course (PUT / UPDATE)'
                  : 'Form Create Course (POST / INSERT)',
              subtitle: 'Course Data Manager • Pertemuan 7',
              primaryColor: const Color(0xFF1E293B),
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _codeController,
                        readOnly: widget.isEditing,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: 'Kode Course *',
                          hintText: 'Contoh: MOB06',
                          prefixIcon: const Icon(Icons.tag_rounded),
                          border: const OutlineInputBorder(),
                          helperText: widget.isEditing
                              ? 'Read-only karena menjadi kunci favorites'
                              : 'Unik, minimal 3 karakter',
                        ),
                        validator: (val) {
                          final v = (val ?? '').trim();
                          if (v.isEmpty) return 'Kode course wajib diisi.';
                          if (v.length < 3) return 'Minimal 3 karakter.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Judul Course *',
                          hintText: 'Contoh: REST API & Supabase',
                          prefixIcon: Icon(Icons.title_rounded),
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) {
                          final v = (val ?? '').trim();
                          if (v.isEmpty) return 'Judul course wajib diisi.';
                          if (v.length < 3) return 'Minimal 3 karakter.';
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _creditsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Jumlah SKS (Credits) *',
                          hintText: '1 - 12',
                          prefixIcon: Icon(Icons.credit_card_rounded),
                          border: OutlineInputBorder(),
                        ),
                        validator: (val) {
                          final parsed = int.tryParse((val ?? '').trim());
                          if (parsed == null) return 'SKS harus berupa angka.';
                          if (parsed < 1 || parsed > 12) {
                            return 'SKS harus antara 1 sampai 12.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _status,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Status *',
                          prefixIcon: Icon(Icons.flag_rounded),
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'planned',
                            child: Text('planned - Rencana'),
                          ),
                          DropdownMenuItem(
                            value: 'active',
                            child: Text('active - Aktif'),
                          ),
                          DropdownMenuItem(
                            value: 'done',
                            child: Text('done - Selesai'),
                          ),
                        ],
                        onChanged: isSaving
                            ? null
                            : (val) {
                                if (val != null) setState(() => _status = val);
                              },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo.shade800,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: isSaving ? null : _submit,
                          icon: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_rounded),
                          label: Text(
                            isSaving
                                ? 'Menyimpan...'
                                : (widget.isEditing
                                    ? 'Simpan Perubahan'
                                    : 'Simpan Course Baru'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
