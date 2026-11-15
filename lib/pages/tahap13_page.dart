import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/app_drawer.dart';

// ============================================================================
// TAHAP 13: FORM INPUT DAN VALIDASI
// ============================================================================

/// Halaman demonstrasi praktikum Tahap 13:
/// - 51. Buat form feedback sederhana dengan field Nama, NIM, dan komentar.
/// - 52. Nama dan NIM boleh terisi default dari konstanta identitas.
/// - 53. Komentar wajib minimal 5 karakter.
/// - 54. Validasi form sebelum menampilkan hasil.
class Tahap13Page extends StatefulWidget {
  const Tahap13Page({super.key});

  @override
  State<Tahap13Page> createState() => _Tahap13PageState();
}

class _Tahap13PageState extends State<Tahap13Page> {
  // GlobalKey untuk mengontrol state dan validasi Form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // 52. Controller Nama & NIM terisi default dari konstanta identitas mahasiswa
  late final TextEditingController _nameController;
  late final TextEditingController _nimController;
  final TextEditingController _commentController = TextEditingController();

  // Data hasil submit setelah validasi berhasil (Butir 54)
  Map<String, dynamic>? _submittedFeedback;

  @override
  void initState() {
    super.initState();
    // 52. Default terisi dari konstanta identitas
    _nameController = TextEditingController(text: studentName);
    _nimController = TextEditingController(text: studentId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentTahap: 13),
      appBar: AppBar(
        title: const Text('Tahap 13: Form Input & Validasi'),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.teal.shade50.withValues(alpha: 0.25),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ==========================================================
              // HEADER IDENTITAS MAHASISWA
              // ==========================================================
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
                          Icons.assignment_turned_in,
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
                              'Praktikum Mobile - Tahap 13',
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
              const SizedBox(height: 16),

              // ==========================================================
              // KARTU MATERI INTI FORM & VALIDASI
              // ==========================================================
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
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
                          Icon(Icons.rule_rounded, color: Colors.teal.shade800),
                          const SizedBox(width: 8),
                          Text(
                            'Materi: Form, TextFormField & GlobalKey',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                              color: Colors.teal.shade900,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 18),
                      const Text(
                        'Widget Form membungkus beberapa TextFormField. GlobalKey<FormState> digunakan untuk memanggil formKey.currentState!.validate() sebelum aksi submit diproses.',
                        style: TextStyle(fontSize: 12, height: 1.4),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E2E),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'final formKey = GlobalKey<FormState>();\n'
                          'if (formKey.currentState!.validate()) {\n'
                          '  // Data valid, tampilkan hasil\n'
                          '}',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 11,
                            color: Color(0xFF89DDFF),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ==========================================================
              // 51. FORM FEEDBACK SEDERHANA (NAMA, NIM, KOMENTAR)
              // ==========================================================
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.feedback_outlined, color: Colors.teal),
                                SizedBox(width: 8),
                                Text(
                                  'Formulir Feedback Praktikum',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            // Tombol reset ke default identitas
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                              ),
                              icon: const Icon(Icons.restore, size: 16),
                              label: const Text('Default ID', style: TextStyle(fontSize: 11)),
                              onPressed: () {
                                setState(() {
                                  _nameController.text = studentName;
                                  _nimController.text = studentId;
                                });
                              },
                            ),
                          ],
                        ),
                        const Divider(height: 20),

                        // 51 & 52. Field 1: Nama Mahasiswa
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Nama Mahasiswa *',
                            hintText: 'Masukkan nama lengkap',
                            prefixIcon: const Icon(Icons.person, color: Colors.teal),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            helperText: '52. Terisi default dari konstanta identitas',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama wajib diisi!';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // 51 & 52. Field 2: NIM Mahasiswa
                        TextFormField(
                          controller: _nimController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Nomor Induk Mahasiswa (NIM) *',
                            hintText: 'Masukkan NIM',
                            prefixIcon: const Icon(Icons.badge, color: Colors.teal),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            helperText: '52. Terisi default dari konstanta identitas',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'NIM wajib diisi!';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),

                        // 51 & 53. Field 3: Komentar (Minimal 5 karakter)
                        TextFormField(
                          controller: _commentController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Komentar / Feedback *',
                            hintText: 'Tuliskan ulasan minimal 5 karakter...',
                            prefixIcon: const Icon(Icons.comment, color: Colors.teal),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            helperText: '53. Komentar wajib diisi minimal 5 karakter',
                          ),
                          // 53. Validator: Komentar wajib minimal 5 karakter
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Komentar wajib diisi!';
                            }
                            if (value.trim().length < 5) {
                              return 'Komentar minimal 5 karakter (saat ini ${value.trim().length} karakter)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // 54. Tombol Submit dengan Validasi Form
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 46,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal.shade800,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  icon: const Icon(Icons.send),
                                  label: const Text(
                                    'Kirim Feedback (Validasi)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  onPressed: () {
                                    // 54. Validasi form sebelum menampilkan hasil
                                    if (_formKey.currentState!.validate()) {
                                      setState(() {
                                        _submittedFeedback = {
                                          'nama': _nameController.text.trim(),
                                          'nim': _nimController.text.trim(),
                                          'komentar': _commentController.text.trim(),
                                          'timestamp': DateTime.now(),
                                        };
                                      });

                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: const Row(
                                            children: [
                                              Icon(Icons.check_circle, color: Colors.white),
                                              SizedBox(width: 8),
                                              Text('Validasi Lolos! Feedback berhasil direkam.'),
                                            ],
                                          ),
                                          backgroundColor: Colors.teal.shade800,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    } else {
                                      // Jika validasi gagal
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Form tidak valid! Periksa pesan error di atas.'),
                                          backgroundColor: Colors.red,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () {
                                _formKey.currentState!.reset();
                                setState(() {
                                  _commentController.clear();
                                  _submittedFeedback = null;
                                  _nameController.text = studentName;
                                  _nimController.text = studentId;
                                });
                              },
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ==========================================================
              // 54. KARTU HASIL FORMULIR (DITAMPILKAN SETELAH VALIDASI LOLOS)
              // ==========================================================
              if (_submittedFeedback != null) ...[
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.check_circle, color: Colors.teal, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  '54. Hasil Validasi Form (Sukses):',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.teal,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                'Validated',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.teal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        _buildResultRow('Nama Pengirim', _submittedFeedback!['nama']),
                        const SizedBox(height: 6),
                        _buildResultRow('NIM Pengirim', _submittedFeedback!['nim']),
                        const SizedBox(height: 6),
                        _buildResultRow('Komentar Masuk', _submittedFeedback!['komentar']),
                        const SizedBox(height: 6),
                        _buildResultRow(
                          'Waktu Validasi',
                          '${(_submittedFeedback!['timestamp'] as DateTime).hour.toString().padLeft(2, '0')}:'
                          '${(_submittedFeedback!['timestamp'] as DateTime).minute.toString().padLeft(2, '0')}:'
                          '${(_submittedFeedback!['timestamp'] as DateTime).second.toString().padLeft(2, '0')} WIB',
                        ),
                      ],
                    ),
                  ),
                ),
              ] else ...[
                // Petunjuk Sebelum Submit
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.grey, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Silakan lengkapi komentar (minimal 5 karakter) lalu tekan tombol Kirim Feedback untuk memvalidasi form.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ),
        const Text(': ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }
}

