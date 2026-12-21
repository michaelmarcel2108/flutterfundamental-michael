import 'package:flutter/material.dart';
import '../widgets/identity_banner.dart';

/// Halaman Detail Kursus untuk Mini Project Tahap 15
/// Menerima objek data course melalui constructor dan mendukung returning result.
class ExplorerCourseDetailPage extends StatefulWidget {
  final Map<String, dynamic> course;
  final bool initialFavorite;

  const ExplorerCourseDetailPage({
    super.key,
    required this.course,
    this.initialFavorite = false,
  });

  @override
  State<ExplorerCourseDetailPage> createState() => _ExplorerCourseDetailPageState();
}

class _ExplorerCourseDetailPageState extends State<ExplorerCourseDetailPage> {
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.initialFavorite;
  }

  @override
  Widget build(BuildContext context) {
    final String code = widget.course['code']?.toString() ?? 'MOB';
    final String title = widget.course['title']?.toString() ?? 'Course Title';
    final int credits = (widget.course['credits'] as num?)?.toInt() ?? 2;
    final String status = widget.course['status']?.toString() ?? 'planned';
    final List<Map<String, String>> syllabus = _getSyllabusForCourse(code);

    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    switch (status.toLowerCase()) {
      case 'done':
        statusColor = Colors.teal;
        statusLabel = 'Selesai Ditempuh';
        statusIcon = Icons.check_circle_rounded;
        break;
      case 'active':
        statusColor = Colors.indigo;
        statusLabel = 'Sedang Berjalan';
        statusIcon = Icons.play_circle_fill_rounded;
        break;
      default:
        statusColor = Colors.deepOrange;
        statusLabel = 'Direncanakan';
        statusIcon = Icons.schedule_rounded;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail: $code'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: _isFavorite ? Colors.redAccent : Colors.white,
            ),
            tooltip: _isFavorite ? 'Hapus Favorit' : 'Jadikan Favorit',
            onPressed: () {
              setState(() {
                _isFavorite = !_isFavorite;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isFavorite
                        ? '$title ditambahkan ke daftar Favorit!'
                        : '$title dihapus dari Favorit.',
                  ),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Identitas Mahasiswa Pengakses
            const IdentityBanner(
              title: 'Identitas Mahasiswa Pengakses',
              primaryColor: Color(0xFF1E293B),
            ),
            const SizedBox(height: 16),

            // Kartu Header Kursus
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: statusColor.withValues(alpha: 0.4)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            code,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                        ),
                        Chip(
                          avatar: Icon(statusIcon, size: 16, color: statusColor),
                          label: Text(
                            statusLabel,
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
                    const SizedBox(height: 12),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Beban Studi: $credits SKS  •  Semester Gasal TRPL',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Silabus & Deskripsi Modul
            Card(
              elevation: 1.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.menu_book_rounded, color: Colors.indigo),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Silabus & Capaian Pembelajaran',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    ...syllabus.map(
                      (item) => _buildSyllabusItem(
                        item['title'] ?? '',
                        item['desc'] ?? '',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Aksi Bawah
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
                    label: Text(
                      _isFavorite ? 'Simpan Favorit' : 'Tandai Favorit',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () {
                      // Kembali ke halaman sebelumnya sambil membawa state favorit terbaru
                      Navigator.pop(context, _isFavorite);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context, _isFavorite),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, String>> _getSyllabusForCourse(String code) {
    switch (code.toUpperCase()) {
      case 'MOB01':
        return const [
          {
            'title': '1. Version Control Basics',
            'desc': 'Memahami commit, staging area, dan alur kerja repositori lokal.',
          },
          {
            'title': '2. Branching & Merging',
            'desc': 'Mengelola branch fitur, pull request, dan resolusi konflik.',
          },
          {
            'title': '3. Kolaborasi GitHub',
            'desc': 'Dokumentasi README, issue tracking, dan push ke remote.',
          },
        ];
      case 'MOB02':
        return const [
          {
            'title': '1. Tipe Data & Null Safety',
            'desc': 'Menguasai variabel final/const, collection, dan sound null safety.',
          },
          {
            'title': '2. OOP di Dart',
            'desc': 'Menerapkan class, constructor, inheritance, dan named parameters.',
          },
          {
            'title': '3. Asynchronous Programming',
            'desc': 'Menggunakan Future, async/await, dan parsing JSON statik.',
          },
        ];
      case 'MOB03':
        return const [
          {
            'title': '1. Pemahaman Arsitektur UI',
            'desc': 'Mempelajari widget tree, layout responsif, dan Material 3.',
          },
          {
            'title': '2. Reusable Components',
            'desc': 'Memisahkan card dan banner menjadi komponen modular yang bersih.',
          },
          {
            'title': '3. Form & User Feedback',
            'desc': 'Validasi input, AlertDialog konfirmasi, dan SnackBar interaktif.',
          },
        ];
      case 'MOB04':
        return const [
          {
            'title': '1. Stack Navigation',
            'desc': 'Perpindahan halaman dengan Navigator.push dan Navigator.pop.',
          },
          {
            'title': '2. Passing Data Constructor',
            'desc': 'Mengirim model data kursus ke detail page dan menerima return value.',
          },
          {
            'title': '3. Adaptive Shell',
            'desc': 'NavigationBar untuk compact/medium dan NavigationRail untuk expanded.',
          },
        ];
      case 'MOB05':
        return const [
          {
            'title': '1. Local State (setState)',
            'desc': 'Mengelola state UI sederhana seperti favorite dan filter tab.',
          },
          {
            'title': '2. Lifting State Up',
            'desc': 'Sinkronisasi data antara daftar kursus, panel detail, dan AppBar.',
          },
          {
            'title': '3. Pengenalan Arsitektur Lanjutan',
            'desc': 'Konsep ChangeNotifier, ValueNotifier, dan pemisahan logika.',
          },
        ];
      case 'MOB06':
        return const [
          {
            'title': '1. Widget & Integration Test',
            'desc': 'Menguji interaksi UI pada beberapa ukuran layar responsif.',
          },
          {
            'title': '2. Static Analysis & Linting',
            'desc': 'Menjaga kualitas kode dengan flutter analyze tanpa warning.',
          },
          {
            'title': '3. Build & Release',
            'desc': 'Mempersiapkan APK/Web build dan dokumentasi bukti praktikum.',
          },
        ];
      default:
        return const [
          {
            'title': '1. Dasar Materi',
            'desc': 'Pengenalan konsep inti dan studi kasus aplikasi mobile.',
          },
          {
            'title': '2. Implementasi Praktikum',
            'desc': 'Latihan hands-on membangun fitur sesuai spesifikasi.',
          },
          {
            'title': '3. Evaluasi & Pengujian',
            'desc': 'Pengujian lintas ukuran layar dan validasi hasil akhir.',
          },
        ];
    }
  }

  Widget _buildSyllabusItem(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.teal, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                Text(
                  desc,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
