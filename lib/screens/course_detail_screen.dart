import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/identity_banner.dart';
import 'course_form_page.dart';

/// Tahap 7, 8, 14 & 15: Halaman Detail Course Data Manager.
/// - Menerima `Course` via constructor dan menyinkronkan data terbaru dari Provider.
/// - Mendukung toggle Favorite (shared state), Edit (PUT/UPDATE), dan Delete (DELETE)
///   dengan AlertDialog konfirmasi + pemeriksaan `context.mounted`.
class CourseDetailScreen extends StatelessWidget {
  final Course course;

  const CourseDetailScreen({
    super.key,
    required this.course,
  });

  Future<void> _confirmAndDelete(BuildContext context, Course current) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: Icon(Icons.delete_forever_rounded, color: Colors.red.shade700, size: 36),
        title: const Text('Hapus Course?'),
        content: Text(
          'Course "${current.code} - ${current.title}" akan dihapus secara permanen. '
          'Jika ada di Favorites, juga akan dibersihkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await context.read<CourseProvider>().deleteCourse(current);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Course ${current.code} berhasil dihapus.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!context.mounted) return;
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
    final provider = context.watch<CourseProvider>();
    // Ambil versi terbaru dari provider bila sudah di-update lewat Edit
    final current = provider.courses.firstWhere(
      (c) => c.code == course.code,
      orElse: () => course,
    );
    final isFav = provider.isFavorite(current.code);
    final statusColor = _statusColorFor(current.status);

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail: ${current.code}'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Edit Course',
            icon: const Icon(Icons.edit_rounded),
            onPressed: provider.isSaving
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseFormPage(initialCourse: current),
                      ),
                    );
                  },
          ),
          IconButton(
            tooltip: isFav ? 'Hapus dari favorit' : 'Tambahkan ke favorit',
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? Colors.redAccent : Colors.white,
            ),
            onPressed: () {
              context.read<CourseProvider>().toggleFavorite(current.code);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isFav
                        ? '${current.title} dihapus dari favorit.'
                        : '${current.title} ditambahkan ke favorit.',
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const IdentityBanner(
              title: 'Course Data Manager • Detail Kursus',
              subtitle: 'CRUD & Favorites sinkron via CourseProvider',
              primaryColor: Color(0xFF1E293B),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: statusColor.withValues(alpha: 0.35)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            current.code,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                        Chip(
                          label: Text(
                            '${current.status} • ${current.statusLabel}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                          backgroundColor: statusColor.withValues(alpha: 0.1),
                          side: BorderSide.none,
                          visualDensity: VisualDensity.compact,
                        ),
                        if (current.id != null)
                          Chip(
                            label: Text(
                              'ID: ${current.id}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      current.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Beban Studi: ${current.credits} SKS • TRPL Undiksha',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const Divider(height: 24),
                    const Text(
                      'Alur Data Halaman Ini:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'DataSource -> CourseRepository -> CourseProvider -> '
                      'CourseDetailScreen (Consumer & read()).',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade700,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: provider.isSaving
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CourseFormPage(initialCourse: current),
                              ),
                            );
                          },
                    icon: const Icon(Icons.edit_rounded, size: 18),
                    label: const Text('Edit Course'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(color: Colors.red.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: (provider.isSaving || current.id == null)
                        ? null
                        : () => _confirmAndDelete(context, current),
                    icon: const Icon(Icons.delete_outline_rounded, size: 18),
                    label: const Text('Hapus'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? Colors.redAccent : Colors.indigo,
              ),
              label: Text(
                isFav ? 'Hapus dari Favorit' : 'Tambahkan ke Favorit',
              ),
              onPressed: () =>
                  context.read<CourseProvider>().toggleFavorite(current.code),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColorFor(String status) {
    switch (status.toLowerCase()) {
      case 'done':
        return Colors.teal;
      case 'active':
        return Colors.indigo;
      default:
        return Colors.deepOrange;
    }
  }
}
