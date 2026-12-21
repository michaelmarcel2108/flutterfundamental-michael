import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/widgets.dart';
import 'course_detail_page.dart';

/// ============================================================================
/// TAHAP 15: MINI PROJECT INTEGRASI - RESPONSIVE COURSE EXPLORER
/// ============================================================================
/// Mengintegrasikan:
/// - Responsive layout: NavigationBar (compact/medium) vs NavigationRail (expanded)
/// - Master-Detail layout pada layar expanded (>= 840 dp)
/// - Passing data ke CourseDetailPage via constructor & return result
/// - Interaksi stateful favorite item kursus
/// - Form feedback dengan validasi, AlertDialog konfirmasi, & SnackBar
/// - Reusable widgets: IdentityBanner & ExplorerCourseCard
class Tahap15Page extends StatefulWidget {
  const Tahap15Page({super.key});

  @override
  State<Tahap15Page> createState() => _Tahap15PageState();
}

class _Tahap15PageState extends State<Tahap15Page> {
  // Indeks navigasi aktif (0: Home, 1: Courses, 2: Profile & Feedback)
  int _selectedIndex = 0;

  // State interaksi: Kumpulan kode kursus favorit
  final Set<String> _favoriteCodes = {'MOB01', 'MOB03'};

  // Kursus yang sedang dipilih untuk panel Master-Detail (Layar Expanded)
  late Map<String, dynamic> _selectedCourseForDetail;

  // GlobalKey & Controller untuk Form Feedback (Tab Profile)
  final GlobalKey<FormState> _feedbackFormKey = GlobalKey<FormState>();
  late final TextEditingController _feedbackNameController;
  late final TextEditingController _feedbackNimController;
  final TextEditingController _feedbackCommentController = TextEditingController();
  String _selectedCategory = 'Materi Praktikum';
  bool _isSubmittingFeedback = false;
  Map<String, dynamic>? _lastSubmittedFeedback;

  @override
  void initState() {
    super.initState();
    _selectedCourseForDetail = fallbackCourses.first;
    _feedbackNameController = TextEditingController(text: studentName);
    _feedbackNimController = TextEditingController(text: studentId);
  }

  @override
  void dispose() {
    _feedbackNameController.dispose();
    _feedbackNimController.dispose();
    _feedbackCommentController.dispose();
    super.dispose();
  }

  void _toggleFavorite(String code, String title) {
    setState(() {
      if (_favoriteCodes.contains(code)) {
        _favoriteCodes.remove(code);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title dihapus dari Favorit.'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        _favoriteCodes.add(code);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.favorite, color: Colors.redAccent, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('$title ditambahkan ke Favorit!'),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  /// Membuka halaman detail di compact/medium dan menerima return value
  Future<void> _openCourseDetail(Map<String, dynamic> course) async {
    final String code = course['code']?.toString() ?? '';
    final bool initialFav = _favoriteCodes.contains(code);

    final dynamic result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExplorerCourseDetailPage(
          course: course,
          initialFavorite: initialFav,
        ),
      ),
    );

    // Update state jika terdapat perubahan status favorit dari detail page
    if (result is bool && mounted) {
      setState(() {
        if (result) {
          _favoriteCodes.add(code);
        } else {
          _favoriteCodes.remove(code);
        }
      });
    }
  }

  /// Submit Form Feedback dengan AlertDialog & Loading
  Future<void> _submitFeedback() async {
    if (!_feedbackFormKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan lengkapi formulir dengan benar.'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Tampilkan AlertDialog konfirmasi aksi penting
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.mark_email_read_rounded, color: Colors.indigo, size: 36),
        title: const Text('Kirim Feedback Praktikum?'),
        content: Text(
          'Apakah Anda yakin ingin mengirim ulasan kategori "$_selectedCategory" ini?',
          style: const TextStyle(fontSize: 13.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Kirim'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      setState(() => _isSubmittingFeedback = true);

      // Simulasi loading feedback
      await Future.delayed(const Duration(milliseconds: 1400));
      if (!mounted) return;

      setState(() {
        _isSubmittingFeedback = false;
        _lastSubmittedFeedback = {
          'nama': _feedbackNameController.text.trim(),
          'nim': _feedbackNimController.text.trim(),
          'kategori': _selectedCategory,
          'komentar': _feedbackCommentController.text.trim(),
          'waktu': DateTime.now(),
        };
        _feedbackCommentController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text('Feedback berhasil dikirim dan divalidasi!'),
              ),
            ],
          ),
          backgroundColor: Colors.teal.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Breakpoint Material 3: Expanded jika lebar >= 840 dp
        final bool isExpanded = constraints.maxWidth >= 840;

        return Scaffold(
          drawer: const AppDrawer(currentTahap: 15),
          appBar: AppBar(
            title: const Text('Course Explorer'),
            backgroundColor: Colors.indigo.shade800,
            foregroundColor: Colors.white,
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.amberAccent, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${_favoriteCodes.length} Favorit',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: isExpanded
              ? Row(
                  children: [
                    // Layar Expanded: Menggunakan NavigationRail di sebelah kiri
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
                      labelType: NavigationRailLabelType.all,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: CircleAvatar(
                          backgroundColor: Colors.indigo.shade100,
                          child: const Icon(Icons.explore_rounded, color: Colors.indigo),
                        ),
                      ),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard),
                          label: Text('Home'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.menu_book_outlined),
                          selectedIcon: Icon(Icons.menu_book),
                          label: Text('Courses'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.person_outline),
                          selectedIcon: Icon(Icons.person),
                          label: Text('Profile'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(
                      child: Container(
                        color: Colors.indigo.shade50.withValues(alpha: 0.2),
                        child: _buildCurrentContent(isExpanded, constraints.maxWidth),
                      ),
                    ),
                  ],
                )
              : Container(
                  color: Colors.indigo.shade50.withValues(alpha: 0.2),
                  child: _buildCurrentContent(isExpanded, constraints.maxWidth),
                ),
          // Layar Compact & Medium (< 840 dp): Menggunakan NavigationBar di bawah
          bottomNavigationBar: isExpanded
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
                  indicatorColor: Colors.indigo.shade100,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.dashboard_outlined),
                      selectedIcon: Icon(Icons.dashboard, color: Colors.indigo),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book, color: Colors.indigo),
                      label: 'Courses',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person, color: Colors.indigo),
                      label: 'Profile',
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildCurrentContent(bool isExpanded, double availableWidth) {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeTab(isExpanded, availableWidth);
      case 1:
        return _buildCoursesTab(isExpanded, availableWidth);
      case 2:
      default:
        return _buildProfileTab(isExpanded, availableWidth);
    }
  }

  // ==========================================================================
  // TAB 1: HOME CONTENT
  // ==========================================================================
  Widget _buildHomeTab(bool isExpanded, double availableWidth) {
    final int totalCredits = fallbackCourses.fold<int>(
      0,
      (sum, item) => sum + ((item['credits'] as num?)?.toInt() ?? 0),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Reusable Widget: Banner Identitas Mahasiswa
          const IdentityBanner(
            title: 'Tahap 15 • Mini Project Integrasi',
            subtitle: 'Teknologi Rekayasa Perangkat Lunak - Undiksha',
          ),
          const SizedBox(height: 16),

          // Kartu Sambutan & Intro
          Card(
            elevation: 1.5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Colors.amber.shade800),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Selamat Datang di Course Explorer!',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Aplikasi ini menggabungkan Responsive Layout (NavigationBar & NavigationRail), '
                    'Master-Detail Grid, Passing Data antar layar, Stateful Favorite, dan Form Validation '
                    'dalam satu sistem terpadu.',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Ringkasan Statistik Responsif
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Total Kursus',
                  '${fallbackCourses.length}',
                  Icons.menu_book_rounded,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  'Total SKS',
                  '$totalCredits SKS',
                  Icons.credit_card_rounded,
                  Colors.teal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  'Favorit',
                  '${_favoriteCodes.length}',
                  Icons.favorite_rounded,
                  Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Kursus Pilihan / Favorit Terkini
          const Text(
            'Kursus Pilihan Cepat',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...fallbackCourses.take(3).map((course) {
            final String code = course['code']?.toString() ?? '';
            final bool isFav = _favoriteCodes.contains(code);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: ExplorerCourseCard(
                course: course,
                isFavorite: isFav,
                onTap: () => _openCourseDetail(course),
                onFavoriteToggle: () => _toggleFavorite(code, course['title'] ?? ''),
              ),
            );
          }),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => _selectedIndex = 1),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('Lihat Semua Kursus'),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // TAB 2: COURSES CONTENT (RESPONSIF & MASTER-DETAIL)
  // ==========================================================================
  Widget _buildCoursesTab(bool isExpanded, double availableWidth) {
    // Pada layar Expanded: Tampilkan Master-Detail Layout
    if (isExpanded) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sisi Kiri: Daftar Kursus (Master List)
          Expanded(
            flex: 5,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IdentityBanner(
                    title: 'Katalog Course Explorer • Expanded',
                    subtitle: 'Mode Master-Detail',
                    primaryColor: Color(0xFF1E293B),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Daftar Kursus (Master View)',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Chip(
                        label: Text('${fallbackCourses.length} Kursus'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Grid 2 kolom di dalam master panel sisi kiri dengan tinggi aman
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: fallbackCourses.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 152,
                    ),
                    itemBuilder: (context, index) {
                      final item = fallbackCourses[index];
                      final String code = item['code']?.toString() ?? '';
                      final bool isSelected = item['code'] == _selectedCourseForDetail['code'];
                      return ExplorerCourseCard(
                        course: item,
                        isFavorite: _favoriteCodes.contains(code),
                        isSelected: isSelected,
                        onTap: () {
                          setState(() {
                            _selectedCourseForDetail = item;
                          });
                        },
                        onFavoriteToggle: () => _toggleFavorite(code, item['title'] ?? ''),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1, thickness: 1),

          // Sisi Kanan: Panel Detail (Detail View)
          Expanded(
            flex: 4,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: _buildDetailPanel(_selectedCourseForDetail),
            ),
          ),
        ],
      );
    }

    // Pada layar Compact (< 600 dp) & Medium (600 - 839 dp)
    final bool isCompact = availableWidth < 600;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IdentityBanner(
            title: isCompact
                ? 'Katalog Kursus • Compact'
                : 'Katalog Kursus • Medium',
            subtitle: 'TRPL Universitas Pendidikan Ganesha',
            primaryColor: const Color(0xFF1E293B),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  isCompact
                      ? 'Daftar Kursus (1 Kolom)'
                      : 'Daftar Kursus (Grid 2 Kolom)',
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text('${fallbackCourses.length} Item'),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isCompact)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: fallbackCourses.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = fallbackCourses[index];
                final String code = item['code']?.toString() ?? '';
                return ExplorerCourseCard(
                  course: item,
                  isFavorite: _favoriteCodes.contains(code),
                  onTap: () => _openCourseDetail(item),
                  onFavoriteToggle: () => _toggleFavorite(code, item['title'] ?? ''),
                );
              },
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: fallbackCourses.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 152,
              ),
              itemBuilder: (context, index) {
                final item = fallbackCourses[index];
                final String code = item['code']?.toString() ?? '';
                return ExplorerCourseCard(
                  course: item,
                  isFavorite: _favoriteCodes.contains(code),
                  onTap: () => _openCourseDetail(item),
                  onFavoriteToggle: () => _toggleFavorite(code, item['title'] ?? ''),
                );
              },
            ),
        ],
      ),
    );
  }

  /// Detail Panel Sisi Kanan untuk Layar Expanded
  Widget _buildDetailPanel(Map<String, dynamic> course) {
    final String code = course['code']?.toString() ?? '';
    final String title = course['title']?.toString() ?? '';
    final int credits = (course['credits'] as num?)?.toInt() ?? 2;
    final bool isFav = _favoriteCodes.contains(code);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Detail Kursus (Panel Expanded)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        code,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? Colors.red : Colors.grey,
                      ),
                      onPressed: () => _toggleFavorite(code, title),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Beban Perkuliahan: $credits SKS  •  TRPL Undiksha',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const Divider(height: 24),
                const Text(
                  'Capaian Pembelajaran:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                ),
                const SizedBox(height: 8),
                const Text(
                  '• Pemrograman Mobile Berbasis Flutter\n'
                  '• Responsive Layout & Adaptive Multi-Screen\n'
                  '• Form State, Dialog Feedback, & Lifecycle',
                  style: TextStyle(fontSize: 12.5, height: 1.45),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: const Text('Buka Layar Penuh (Detail Page)'),
                  onPressed: () => _openCourseDetail(course),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // TAB 3: PROFILE & FEEDBACK FORM CONTENT
  // ==========================================================================
  Widget _buildProfileTab(bool isExpanded, double availableWidth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner Identitas Mahasiswa
          const IdentityBanner(
            title: 'Profil Mahasiswa Pemilik Aplikasi',
            subtitle: 'Jurusan Teknik Informatika - Undiksha',
            primaryColor: Color(0xFF1E293B),
          ),
          const SizedBox(height: 16),

          // Formulir Feedback Praktikum
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Form(
                key: _feedbackFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.rate_review_rounded, color: Colors.indigo),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Formulir Ulasan & Feedback Praktikum',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),

                    // Field 1: Nama Mahasiswa
                    TextFormField(
                      controller: _feedbackNameController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Lengkap *',
                        prefixIcon: Icon(Icons.person, color: Colors.indigo),
                        border: OutlineInputBorder(),
                        helperText: 'Terisi otomatis dari konstanta identitas',
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'Nama wajib diisi!'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // Field 2: NIM
                    TextFormField(
                      controller: _feedbackNimController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Induk Mahasiswa (NIM) *',
                        prefixIcon: Icon(Icons.badge, color: Colors.indigo),
                        border: OutlineInputBorder(),
                        helperText: 'Terisi otomatis dari konstanta identitas',
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'NIM wajib diisi!'
                          : null,
                    ),
                    const SizedBox(height: 14),

                    // Field 3: Kategori Feedback
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCategory,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Kategori Feedback *',
                        prefixIcon: Icon(Icons.category, color: Colors.indigo),
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Materi Praktikum',
                          child: Text('Materi Praktikum'),
                        ),
                        DropdownMenuItem(
                          value: 'Tampilan UI & Responsif',
                          child: Text('Tampilan UI & Responsif'),
                        ),
                        DropdownMenuItem(
                          value: 'Kinerja Aplikasi',
                          child: Text('Kinerja Aplikasi'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedCategory = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    // Field 4: Komentar (Minimal 5 Karakter)
                    TextFormField(
                      controller: _feedbackCommentController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Ulasan / Komentar *',
                        hintText: 'Tuliskan ulasan minimal 5 karakter...',
                        prefixIcon: Icon(Icons.comment, color: Colors.indigo),
                        border: OutlineInputBorder(),
                        helperText: 'Wajib diisi minimal 5 karakter',
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Komentar wajib diisi!';
                        }
                        if (val.trim().length < 5) {
                          return 'Minimal 5 karakter (saat ini ${val.trim().length} karakter)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // Tombol Submit dengan Dialog Konfirmasi & Loading
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo.shade800,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _isSubmittingFeedback ? null : _submitFeedback,
                        child: _isSubmittingFeedback
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Text('Menyimpan Feedback...'),
                                ],
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.send_rounded),
                                  SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      'Kirim Feedback (Validasi & Dialog)',
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Tampilan Hasil Feedback Setelah Berhasil
          if (_lastSubmittedFeedback != null) ...[
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Colors.teal, width: 1.5),
              ),
              color: Colors.teal.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.teal),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Feedback Terakhir Tersimpan (Validasi Sukses)',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    _buildFeedbackRow('Nama', _lastSubmittedFeedback!['nama']),
                    const SizedBox(height: 4),
                    _buildFeedbackRow('NIM', _lastSubmittedFeedback!['nim']),
                    const SizedBox(height: 4),
                    _buildFeedbackRow('Kategori', _lastSubmittedFeedback!['kategori']),
                    const SizedBox(height: 4),
                    _buildFeedbackRow('Komentar', _lastSubmittedFeedback!['komentar']),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        ),
        const Text(': ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
