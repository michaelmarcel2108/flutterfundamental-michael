import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/app_drawer.dart';

// ============================================================================
// TAHAP 8: PASSING DATA DARI LIST KE DETAIL PAGE
// ============================================================================

/// Halaman demonstrasi praktikum Tahap 8:
/// - 31. Gunakan list course dari pertemuan sebelumnya.
/// - 32. Setiap ListTile/Card dapat ditekan.
/// - 33. Kirim Map course ke CourseDetailPage via constructor.
/// - 34. Tampilkan title, code, credits/status, serta Nama dan NIM mahasiswa pada detail.
class Tahap8Page extends StatelessWidget {
  const Tahap8Page({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentTahap: 8),
      appBar: AppBar(
        title: const Text('Tahap 8: Passing Data ke Detail'),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.teal.shade50.withValues(alpha: 0.25),
        child: FutureBuilder<Map<String, dynamic>>(
          future: loadStudentData(),
          builder: (context, snapshot) {
            // 31. Mengambil list course dari JSON pertemuan sebelumnya (fallback jika loading)
            List<dynamic> courses = fallbackCourses;
            if (snapshot.hasData && snapshot.data != null) {
              final data = snapshot.data!;
              if (data['courses'] is List) {
                courses = data['courses'] as List<dynamic>;
              }
            }

            return ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // ========================================================
                // HEADER IDENTITAS MAHASISWA & PENJELASAN TAHAP 8
                // ========================================================
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  color: Colors.teal.shade800,
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.school,
                            color: Colors.teal,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Praktikum Mobile - Tahap 8',
                                style: TextStyle(
                                  color: Colors.tealAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                studentName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.5,
                                ),
                              ),
                              Text(
                                'NIM: $studentId  •  TRPL Undiksha',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Kartu Penjelasan Singkat Konsep Constructor Passing
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: Colors.teal.shade200),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.teal.shade800,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Materi: Passing Data via Constructor',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.teal.shade900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Screen detail menerima data melalui constructor, sehingga satu widget CourseDetailPage dapat digunakan ulang untuk menampilkan detail mata kuliah apapun secara dinamis.',
                          style: TextStyle(fontSize: 12, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Header List Materi
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.list_alt_rounded,
                          color: Colors.teal.shade800,
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          '31. Daftar Kursus (Ketuk untuk Detail)',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${courses.length} Kursus',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // ========================================================
                // 31, 32, & 33. LIST COURSE (CARD/LISTTILE DAPAT DITEKAN)
                // ========================================================
                ...courses.map((item) {
                  final Map<String, dynamic> course = Map<String, dynamic>.from(
                    item as Map,
                  );
                  final String code = course['code']?.toString() ?? 'MOB';
                  final String title = course['title']?.toString() ?? 'Course';
                  final int credits = (course['credits'] as num?)?.toInt() ?? 2;
                  final String status =
                      course['status']?.toString().toLowerCase() ?? 'planned';

                  Color statusColor;
                  IconData statusIcon;
                  String statusLabel;
                  switch (status) {
                    case 'done':
                      statusColor = Colors.green;
                      statusIcon = Icons.check_circle_rounded;
                      statusLabel = 'Selesai';
                      break;
                    case 'active':
                      statusColor = Colors.blue;
                      statusIcon = Icons.play_circle_fill_rounded;
                      statusLabel = 'Aktif';
                      break;
                    default:
                      statusColor = Colors.orange;
                      statusIcon = Icons.schedule_rounded;
                      statusLabel = 'Rencana';
                  }

                  // 32. Card/ListTile dapat ditekan (onTap)
                  return Card(
                    elevation: 1.5,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade200),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      // 32 & 33. Mengirim Map course ke CourseDetailPage
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CourseDetailPage(course: course),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Row(
                          children: [
                            // Avatar Kode Kursus
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: statusColor.withValues(alpha: 0.3),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                code,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: statusColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Informasi Kursus
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: Color(0xFF1E293B),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: Colors.grey.shade300,
                                          ),
                                        ),
                                        child: Text(
                                          '$credits SKS',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: statusColor.withValues(
                                            alpha: 0.12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              statusIcon,
                                              size: 11,
                                              color: statusColor,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              statusLabel,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: statusColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            // Ikon Navigasi Panah
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 15,
                              color: Colors.grey.shade400,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ============================================================================
// MATERI TAHAP 8: COURSE DETAIL PAGE
// - Menerima data melalui constructor: final Map<String, dynamic> course;
// - 34. Menampilkan title, code, credits/status, serta Nama dan NIM mahasiswa.
// ============================================================================

class CourseDetailPage extends StatelessWidget {
  final Map<String, dynamic> course;

  const CourseDetailPage({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    final String code = course['code']?.toString() ?? 'MOB';
    final String title = course['title']?.toString() ?? 'Judul Kursus';
    final int credits = (course['credits'] as num?)?.toInt() ?? 2;
    final String status =
        course['status']?.toString().toLowerCase() ?? 'planned';

    Color statusColor;
    IconData statusIcon;
    String statusLabel;
    String statusDescription;

    switch (status) {
      case 'done':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle_rounded;
        statusLabel = 'Telah Selesai (Done)';
        statusDescription =
            'Mata kuliah / topik ini telah dipelajari dan diselesaikan pada pertemuan sebelumnya.';
        break;
      case 'active':
        statusColor = Colors.blue;
        statusIcon = Icons.play_circle_fill_rounded;
        statusLabel = 'Sedang Berlangsung (Active)';
        statusDescription =
            'Topik ini sedang dipelajari pada modul praktikum saat ini.';
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = Icons.schedule_rounded;
        statusLabel = 'Direncanakan (Planned)';
        statusDescription =
            'Materi ini dijadwalkan untuk dipelajari pada pertemuan praktikum berikutnya.';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail: $code'),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.grey.shade50,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==========================================================
              // 34. IDENTITAS MAHASISWA PADA DETAIL PAGE
              // ==========================================================
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: Colors.teal.shade800,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, color: Colors.teal, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Mahasiswa TRPL Undiksha',
                              style: TextStyle(
                                color: Colors.tealAccent,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              studentName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'NIM: $studentId',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ==========================================================
              // 34. DETAIL COURSE: CODE, TITLE, CREDITS, & STATUS
              // ==========================================================
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Kode Kursus & Badge Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              code,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: statusColor,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(statusIcon, size: 13, color: statusColor),
                                const SizedBox(width: 4),
                                Text(
                                  statusLabel,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Judul Kursus (Title)
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                          height: 1.25,
                        ),
                      ),
                      const Divider(height: 24),

                      // Rincian Informasi
                      _buildDetailRow(
                        icon: Icons.credit_card,
                        label: 'Bobot Satuan Kredit Semester:',
                        value: '$credits SKS',
                        color: Colors.indigo,
                      ),
                      const SizedBox(height: 10),
                      _buildDetailRow(
                        icon: Icons.flag,
                        label: 'Status Pengerjaan Materi:',
                        value: statusLabel,
                        color: statusColor,
                      ),
                      const SizedBox(height: 10),
                      _buildDetailRow(
                        icon: Icons.code,
                        label: 'Format Data Diterima:',
                        value: 'Map<String, dynamic>',
                        color: Colors.teal,
                      ),
                      const SizedBox(height: 14),

                      // Penjelasan Status
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.info, size: 16, color: statusColor),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                statusDescription,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.black87,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Kartu Edukasi Passing Data
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.terminal, color: Colors.teal),
                          SizedBox(width: 8),
                          Text(
                            'Cuplikan Kode Constructor Passing (Materi 8)',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E2E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '// Navigasi dengan data course\n'
                          'Navigator.push(\n'
                          '  context,\n'
                          '  MaterialPageRoute(\n'
                          '    builder: (_) => CourseDetailPage(course: course),\n'
                          '  ),\n'
                          ');',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            color: Color(0xFF89DDFF),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Tombol Kembali
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.teal.shade700),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(Icons.arrow_back, color: Colors.teal.shade800),
                  label: Text(
                    'Kembali ke Daftar Kursus',
                    style: TextStyle(
                      color: Colors.teal.shade900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: Colors.black87),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12.5,
            color: color,
          ),
        ),
      ],
    );
  }
}

