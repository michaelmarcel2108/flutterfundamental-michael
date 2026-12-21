import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/identity_banner.dart';

/// Tahap 13 & 14: Halaman Detail Course Explorer v2
/// - Menerima object Course melalui constructor.
/// - Membaca & mengubah status favorit langsung dari CourseProvider
///   (single source of truth) sehingga sinkron dengan Home, Courses, dan Favorites.
class CourseDetailScreen extends StatelessWidget {
  final Course course;

  const CourseDetailScreen({
    super.key,
    required this.course,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColorFor(course.status);

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail: ${course.code}'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        actions: [
          // Consumer membatasi rebuild hanya pada ikon favorit di AppBar (Tahap 7)
          Consumer<CourseProvider>(
            builder: (context, provider, _) {
              final isFav = provider.isFavorite(course.code);
              return IconButton(
                tooltip: isFav ? 'Hapus dari favorit' : 'Tambahkan ke favorit',
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? Colors.redAccent : Colors.white,
                ),
                // read() digunakan pada event handler (tidak memicu listen)
                onPressed: () {
                  context.read<CourseProvider>().toggleFavorite(course.code);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isFav
                            ? '${course.title} dihapus dari favorit.'
                            : '${course.title} ditambahkan ke favorit.',
                      ),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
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
              title: 'Course Explorer v2 • Detail Kursus',
              subtitle: 'State dikelola via CourseProvider',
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
                            course.code,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                        Chip(
                          label: Text(
                            '${course.status} • ${course.statusLabel}',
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
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      course.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Beban Studi: ${course.credits} SKS • TRPL Undiksha',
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
                      'JSON Asset -> CourseService -> CourseRepository -> '
                      'CourseProvider -> CourseDetailScreen (Consumer & read()).',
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
            Consumer<CourseProvider>(
              builder: (context, provider, _) {
                final isFav = provider.isFavorite(course.code);
                return ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isFav ? Colors.red.shade700 : Colors.indigo.shade800,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  ),
                  label: Text(
                    isFav ? 'Hapus dari Favorit' : 'Tambahkan ke Favorit',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: () =>
                      context.read<CourseProvider>().toggleFavorite(course.code),
                );
              },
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
