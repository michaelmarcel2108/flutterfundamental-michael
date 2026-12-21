import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/course_provider.dart';
import '../widgets/course_v2_card.dart';
import '../widgets/identity_banner.dart';
import 'course_detail_screen.dart';

/// Tahap 13: FavoritesScreen
/// Menampilkan hanya course yang difavoritkan dari single source of truth
/// (CourseProvider). Toggle di sini langsung tercermin di Home, Courses, dan Detail.
class FavoritesScreen extends StatelessWidget {
  final ValueChanged<int> onBrowseCourses;

  const FavoritesScreen({
    super.key,
    required this.onBrowseCourses,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final favorites = provider.favoriteCourses;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Favorites • Shared State (Tahap 13)',
            subtitle: 'Tersinkron lintas Home, Courses, Detail & Favorites',
            primaryColor: Color(0xFF881337),
          ),
          const SizedBox(height: 16),
          Text(
            'Kursus Favorit (${favorites.length})',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (provider.isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (favorites.isEmpty)
            Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Belum ada kursus favorit.',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ketuk ikon hati pada halaman Home, Courses, atau Detail '
                      'untuk menambahkan favorit.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: () => onBrowseCourses(1),
                      icon: const Icon(Icons.menu_book_rounded),
                      label: const Text('Jelajahi Kursus'),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final course = favorites[index];
                return CourseV2Card(
                  course: course,
                  isFavorite: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseDetailScreen(course: course),
                      ),
                    );
                  },
                  onFavoriteToggle: () =>
                      context.read<CourseProvider>().toggleFavorite(course.code),
                );
              },
            ),
        ],
      ),
    );
  }
}
