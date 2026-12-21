import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/course_provider.dart';
import '../widgets/app_drawer.dart';
import 'courses_screen.dart';
import 'course_form_page.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'state_lab_screen.dart';

/// Tahap 14: Responsive Shell untuk Course Explorer v2 (Pertemuan 6).
/// - Mempertahankan responsive layout & navigation (NavigationBar vs NavigationRail).
/// - Menggunakan tabs: Home, Courses, Favorites.
/// - Mengambil data melalui CourseProvider -> CourseRepository -> CourseService.
class CourseExplorerV2Shell extends StatefulWidget {
  const CourseExplorerV2Shell({super.key});

  @override
  State<CourseExplorerV2Shell> createState() => _CourseExplorerV2ShellState();
}

class _CourseExplorerV2ShellState extends State<CourseExplorerV2Shell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Memuat data sekali setelah frame pertama jika masih initial (anti double load)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<CourseProvider>();
      if (provider.loadState == CourseLoadState.initial) {
        provider.loadCourses();
      }
    });
  }

  void _openStateLab() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StateLabScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isExpanded = constraints.maxWidth >= 840;

        return Scaffold(
          drawer: const AppDrawer(currentTahap: 60),
          appBar: AppBar(
            titleSpacing: 8,
            title: const Text(
              'Course Data Manager',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 18),
            ),
            backgroundColor: Colors.indigo.shade800,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                tooltip: 'Tambah Course',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.add_circle_outline_rounded),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CourseFormPage()),
                  );
                },
              ),
              IconButton(
                tooltip: 'State & Architecture Lab',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.science_outlined),
                onPressed: _openStateLab,
              ),
              Padding(
                padding: const EdgeInsets.only(right: 10, left: 2),
                child: Center(
                  child: Consumer<CourseProvider>(
                    builder: (_, provider, _) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.favorite_rounded,
                            color: Colors.amberAccent,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${provider.favoriteCount}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: isExpanded
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (idx) =>
                          setState(() => _selectedIndex = idx),
                      labelType: NavigationRailLabelType.all,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: const Icon(
                            Icons.explore_rounded,
                            color: Colors.indigo,
                          ),
                        ),
                      ),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: Text('Home'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.menu_book_outlined),
                          selectedIcon: Icon(Icons.menu_book_rounded),
                          label: Text('Courses'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.favorite_border_rounded),
                          selectedIcon: Icon(Icons.favorite_rounded),
                          label: Text('Favorites'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(
                      child: ColoredBox(
                        color: const Color(0xFFF5F7FC),
                        child: _buildBody(isExpanded, constraints.maxWidth),
                      ),
                    ),
                  ],
                )
              : ColoredBox(
                  color: const Color(0xFFF5F7FC),
                  child: _buildBody(isExpanded, constraints.maxWidth),
                ),
          bottomNavigationBar: isExpanded
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (idx) =>
                      setState(() => _selectedIndex = idx),
                  indicatorColor: Colors.indigo.shade100,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home_rounded, color: Colors.indigo),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(
                        Icons.menu_book_rounded,
                        color: Colors.indigo,
                      ),
                      label: 'Courses',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.favorite_border_rounded),
                      selectedIcon: Icon(
                        Icons.favorite_rounded,
                        color: Colors.indigo,
                      ),
                      label: 'Favorites',
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildBody(bool isExpanded, double availableWidth) {
    switch (_selectedIndex) {
      case 0:
        return HomeScreen(
          onNavigateTab: (idx) => setState(() => _selectedIndex = idx),
          onOpenStateLab: _openStateLab,
        );
      case 1:
        return CoursesScreen(
          isExpanded: isExpanded,
          availableWidth: availableWidth,
        );
      case 2:
      default:
        return FavoritesScreen(
          onBrowseCourses: (idx) => setState(() => _selectedIndex = idx),
        );
    }
  }
}
