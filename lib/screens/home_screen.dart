import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/course_v2_card.dart';
import '../widgets/identity_banner.dart';
import 'course_detail_screen.dart';

/// Home tab untuk Course Explorer v2 (Pertemuan 6).
/// Menampilkan identitas mahasiswa, ringkasan Courses & Favorites dari
/// CourseProvider, serta daftar ringkas course dengan status loading/error/success.
class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenStateLab;

  const HomeScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenStateLab,
  });

  @override
  Widget build(BuildContext context) {
    // context.watch() mendengarkan perubahan loadState, courses, dan error
    final provider = context.watch<CourseProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Course Explorer v2 • Pertemuan 6',
            subtitle: 'Provider • Repository • Service • Model',
          ),
          const SizedBox(height: 16),

          // Metric Cards (Courses & Favorites) memakai Consumer agar fokus rebuild
          Row(
            children: [
              Expanded(
                child: Consumer<CourseProvider>(
                  builder: (_, p, _) => _SummaryMetricCard(
                    label: 'Courses',
                    value: '${p.totalCourses}',
                    icon: Icons.menu_book_rounded,
                    color: Colors.indigo,
                    onTap: () => onNavigateTab(1),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Consumer<CourseProvider>(
                  builder: (_, p, _) => _SummaryMetricCard(
                    label: 'Favorites',
                    value: '${p.favoriteCount}',
                    icon: Icons.favorite_rounded,
                    color: Colors.redAccent,
                    onTap: () => onNavigateTab(2),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Consumer<CourseProvider>(
                  builder: (_, p, _) => _SummaryMetricCard(
                    label: 'Total SKS',
                    value: '${p.totalCredits}',
                    icon: Icons.school_rounded,
                    color: Colors.teal,
                    onTap: () => onNavigateTab(1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Banner shortcut menuju State & Architecture Lab (Tahap 1–7 & 15)
          Card(
            elevation: 0,
            color: const Color(0xFFEEF2FF),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.indigo.withValues(alpha: 0.2)),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.indigo.shade700,
                foregroundColor: Colors.white,
                child: const Icon(Icons.science_rounded, size: 20),
              ),
              title: const Text(
                'State & Architecture Lab',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              subtitle: const Text(
                'Eksperimen Tahap 1–7 & Debugging Kasus A–D (Tahap 15)',
                style: TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: onOpenStateLab,
            ),
          ),
          const SizedBox(height: 20),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Kursus',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton.icon(
                onPressed: () => onNavigateTab(1),
                icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                label: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          _buildCourseStateBody(context, provider),
        ],
      ),
    );
  }

  Widget _buildCourseStateBody(BuildContext context, CourseProvider provider) {
    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: Column(
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text('Memuat courses via Repository > Service...'),
            ],
          ),
        ),
      );
    }

    if (provider.error != null) {
      return Card(
        color: Colors.red.shade50,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.red.shade200),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Gagal Memuat Data (Error State)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                provider.error!,
                style: const TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => context.read<CourseProvider>().loadCourses(),
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (provider.courses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 28),
        child: Center(child: Text('Belum ada data course.')),
      );
    }

    final previewCourses = provider.courses.take(3).toList();
    return Column(
      children: previewCourses
          .map(
            (course) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CourseV2Card(
                course: course,
                isFavorite: provider.isFavorite(course.code),
                onTap: () => _openDetail(context, course),
                onFavoriteToggle: () =>
                    context.read<CourseProvider>().toggleFavorite(course.code),
              ),
            ),
          )
          .toList(),
    );
  }

  void _openDetail(BuildContext context, Course course) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseDetailScreen(course: course),
      ),
    );
  }
}

class _SummaryMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _SummaryMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1.2,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
