import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../providers/course_provider.dart';
import '../widgets/course_v2_card.dart';
import '../widgets/identity_banner.dart';
import 'course_detail_screen.dart';

/// Courses tab untuk Course Explorer v2 (Pertemuan 6).
/// - Responsive: List 1 kolom (compact), Grid 2 kolom (medium), Master-Detail (expanded).
/// - Menampilkan seluruh siklus async state: Loading, Error (dengan tombol Simulasi Error),
///   dan Success.
class CoursesScreen extends StatefulWidget {
  final bool isExpanded;
  final double availableWidth;

  const CoursesScreen({
    super.key,
    required this.isExpanded,
    required this.availableWidth,
  });

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  String? _selectedCode;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();

    if (provider.isLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Memuat daftar kursus...'),
          ],
        ),
      );
    }

    if (provider.error != null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Card(
              color: Colors.red.shade50,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.red.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cloud_off_rounded,
                      color: Colors.red.shade700,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Error State (Tahap 11 & 15 Kasus C)',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      provider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13.5),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo.shade800,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () =>
                          context.read<CourseProvider>().loadCourses(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Muat Ulang Data'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final courses = provider.courses;
    if (courses.isEmpty) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: () => context.read<CourseProvider>().loadCourses(),
          icon: const Icon(Icons.download_rounded),
          label: const Text('Muat Data Course'),
        ),
      );
    }

    final selectedCourse = courses.firstWhere(
      (c) => c.code == _selectedCode,
      orElse: () => courses.first,
    );

    if (widget.isExpanded) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const IdentityBanner(
                    title: 'Katalog Courses v2 • Expanded',
                    subtitle: 'Master-Detail dengan CourseProvider',
                    primaryColor: Color(0xFF1E293B),
                  ),
                  const SizedBox(height: 14),
                  _buildHeaderRow(context, courses.length, 'Master View'),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: courses.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 156,
                    ),
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      return CourseV2Card(
                        course: course,
                        isFavorite: provider.isFavorite(course.code),
                        isSelected: course.code == selectedCourse.code,
                        onTap: () =>
                            setState(() => _selectedCode = course.code),
                        onFavoriteToggle: () => context
                            .read<CourseProvider>()
                            .toggleFavorite(course.code),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildExpandedDetailPane(context, selectedCourse, provider),
            ),
          ),
        ],
      );
    }

    final isCompact = widget.availableWidth < 600;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IdentityBanner(
            title: isCompact
                ? 'Katalog Courses v2 • Compact'
                : 'Katalog Courses v2 • Medium',
            subtitle: 'Data via Provider > Repository > Service',
            primaryColor: const Color(0xFF1E293B),
          ),
          const SizedBox(height: 14),
          _buildHeaderRow(
            context,
            courses.length,
            isCompact ? '1 Kolom' : 'Grid 2 Kolom',
          ),
          const SizedBox(height: 12),
          if (isCompact)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: courses.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final course = courses[index];
                return CourseV2Card(
                  course: course,
                  isFavorite: provider.isFavorite(course.code),
                  onTap: () => _openDetail(context, course),
                  onFavoriteToggle: () => context
                      .read<CourseProvider>()
                      .toggleFavorite(course.code),
                );
              },
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: courses.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 156,
              ),
              itemBuilder: (context, index) {
                final course = courses[index];
                return CourseV2Card(
                  course: course,
                  isFavorite: provider.isFavorite(course.code),
                  onTap: () => _openDetail(context, course),
                  onFavoriteToggle: () => context
                      .read<CourseProvider>()
                      .toggleFavorite(course.code),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHeaderRow(BuildContext context, int count, String modeLabel) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        Text(
          'Daftar Kursus ($modeLabel • $count)',
          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 6,
          children: [
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => context.read<CourseProvider>().loadCourses(),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Reload'),
            ),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red.shade700,
                side: BorderSide(color: Colors.red.shade200),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => context
                  .read<CourseProvider>()
                  .loadCourses(simulateError: true),
              icon: const Icon(Icons.error_outline, size: 16),
              label: const Text('Test Error'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExpandedDetailPane(
    BuildContext context,
    Course course,
    CourseProvider provider,
  ) {
    final isFav = provider.isFavorite(course.code);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Detail Kursus (Panel Expanded)',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.indigo,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        course.code,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: isFav
                          ? 'Hapus dari favorit'
                          : 'Tambahkan ke favorit',
                      icon: Icon(
                        isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFav ? Colors.redAccent : Colors.grey,
                      ),
                      onPressed: () => context
                          .read<CourseProvider>()
                          .toggleFavorite(course.code),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  course.title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${course.credits} SKS • Status: ${course.status} (${course.statusLabel})',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const Divider(height: 24),
                const Text(
                  'Dependency Direction:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  'UI -> CourseProvider -> CourseRepository -> CourseService -> JSON',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo.shade800,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => _openDetail(context, course),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Buka Detail Penuh'),
                ),
              ],
            ),
          ),
        ),
      ],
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
