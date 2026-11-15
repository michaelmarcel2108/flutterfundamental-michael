import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/app_drawer.dart';

// ============================================================================
// TAHAP 14: SNACKBAR, DIALOG, DAN LOADING FEEDBACK
// ============================================================================

/// Halaman demonstrasi praktikum Tahap 14:
/// - 55. Tampilkan SnackBar setelah form valid.
/// - 56. Tambahkan AlertDialog sebelum satu aksi penting.
/// - 57. Tambahkan CircularProgressIndicator untuk simulasi loading singkat.
/// - 58. Jelaskan kapan SnackBar lebih sesuai daripada Dialog.
class Tahap14Page extends StatefulWidget {
  const Tahap14Page({super.key});

  @override
  State<Tahap14Page> createState() => _Tahap14PageState();
}

class _Tahap14PageState extends State<Tahap14Page> {
  // GlobalKey untuk validasi Form
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _nimController;
  final TextEditingController _activityController = TextEditingController();

  // 57. State untuk CircularProgressIndicator (loading simulasi)
  bool _isFormLoading = false;
  bool _isQuickLoading = false;

  // Data tersimpan setelah form divalidasi dan dikonfirmasi
  Map<String, dynamic>? _savedData;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: studentName);
    _nimController = TextEditingController(text: studentId);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _activityController.dispose();
    super.dispose();
  }

  /// 56. Menampilkan AlertDialog sebelum aksi penting (Simpan Data)
  Future<void> _submitWithConfirmation() async {
    // 55. Cek validasi form terlebih dahulu
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 8),
              Text('Form belum valid! Periksa field yang bertanda bintang.'),
            ],
          ),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // 56. Tampilkan AlertDialog konfirmasi aksi penting
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          icon: const Icon(
            Icons.help_outline_rounded,
            color: Colors.indigo,
            size: 40,
          ),
          title: const Text(
            'Konfirmasi Simpan Data',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apakah Anda yakin data identitas dan aktivitas praktikum ini sudah benar?',
                style: TextStyle(fontSize: 13.5, height: 1.4),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.indigo.shade100),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nama : ${_nameController.text.trim()}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'NIM  : ${_nimController.text.trim()}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Ya, Lanjutkan'),
            ),
          ],
        );
      },
    );

    // Jika pengguna mengonfirmasi (memilih 'Ya, Lanjutkan')
    if (confirmed == true && mounted) {
      // 57. Tampilkan CircularProgressIndicator untuk simulasi loading singkat
      setState(() {
        _isFormLoading = true;
      });

      // Simulasi proses asinkronus (jeda 1.5 detik)
      await Future.delayed(const Duration(milliseconds: 1500));

      if (!mounted) return;

      setState(() {
        _isFormLoading = false;
        _savedData = {
          'nama': _nameController.text.trim(),
          'nim': _nimController.text.trim(),
          'aktivitas': _activityController.text.trim(),
          'waktu': DateTime.now(),
        };
      });

      // 55. Tampilkan SnackBar setelah form valid dan proses selesai
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Data berhasil disimpan! (Form Valid & Loading Selesai)',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.indigo.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'OKE',
            textColor: Colors.amberAccent,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  /// 56. AlertDialog untuk aksi penting destruktif (Reset / Hapus Data)
  Future<void> _showDeleteConfirmationDialog() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Colors.redAccent,
            size: 40,
          ),
          title: const Text(
            'Hapus Data Tersimpan?',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'Aksi penting ini akan mengosongkan riwayat data yang telah tersimpan. Tindakan ini tidak dapat dibatalkan.',
            style: TextStyle(fontSize: 13.5, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Ya, Hapus Data'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && mounted) {
      setState(() {
        _savedData = null;
        _activityController.clear();
      });

      // Berikan notifikasi via SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.delete_sweep_outlined, color: Colors.white),
              SizedBox(width: 8),
              Text('Data tersimpan telah berhasil dihapus.'),
            ],
          ),
          backgroundColor: Colors.blueGrey,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  /// 57. Simulasi loading singkat mandiri (Quick Server Fetch)
  Future<void> _simulateQuickLoading() async {
    setState(() {
      _isQuickLoading = true;
    });

    await Future.delayed(const Duration(milliseconds: 1800));

    if (!mounted) return;

    setState(() {
      _isQuickLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.cloud_done_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text('Simulasi loading server selesai! Status: 200 OK.'),
          ],
        ),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentTahap: 14),
      appBar: AppBar(
        title: const Text('Tahap 14: SnackBar, Dialog & Loading'),
        backgroundColor: Colors.indigo.shade800,
        foregroundColor: Colors.white,
      ),
      body: Container(
        color: Colors.indigo.shade50.withValues(alpha: 0.25),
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
                color: Colors.indigo.shade800,
                child: Padding(
                  padding: const EdgeInsets.all(18.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.notifications_active_rounded,
                          color: Colors.indigo,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Praktikum Mobile - Tahap 14',
                              style: TextStyle(
                                color: Colors.amberAccent,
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
              // KARTU MATERI INTI (SNACKBAR & DIALOG)
              // ==========================================================
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.indigo.shade200),
                ),
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.indigo.shade800),
                          const SizedBox(width: 8),
                          Text(
                            'Materi: Feedback & UI Dialog',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                              color: Colors.indigo.shade900,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 18),
                      const Text(
                        '1. ScaffoldMessenger.of(context).showSnackBar() untuk feedback transien.\n'
                        '2. showDialog() + AlertDialog() untuk interaksi modal penting.\n'
                        '3. CircularProgressIndicator() memberi kepastian visual status pemrosesan.',
                        style: TextStyle(fontSize: 12.5, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ==========================================================
              // FORMULIR DENGAN VALIDASI, DIALOG & LOADING (POIN 55, 56, 57)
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
                        const Row(
                          children: [
                            Icon(Icons.edit_note_rounded, color: Colors.indigo),
                            SizedBox(width: 8),
                            Text(
                              'Form Input Kegiatan Praktikum',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),

                        // Field 1: Nama Mahasiswa
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Nama Mahasiswa *',
                            prefixIcon: const Icon(Icons.person, color: Colors.indigo),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) => (value == null || value.trim().isEmpty)
                              ? 'Nama tidak boleh kosong!'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        // Field 2: NIM Mahasiswa
                        TextFormField(
                          controller: _nimController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'NIM Mahasiswa *',
                            prefixIcon: const Icon(Icons.badge, color: Colors.indigo),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) => (value == null || value.trim().isEmpty)
                              ? 'NIM tidak boleh kosong!'
                              : null,
                        ),
                        const SizedBox(height: 14),

                        // Field 3: Deskripsi Kegiatan (Minimal 5 karakter)
                        TextFormField(
                          controller: _activityController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Deskripsi Kegiatan / Laporan *',
                            hintText: 'Minimal 5 karakter...',
                            prefixIcon: const Icon(Icons.description, color: Colors.indigo),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Deskripsi kegiatan wajib diisi!';
                            }
                            if (value.trim().length < 5) {
                              return 'Minimal 5 karakter (saat ini ${value.trim().length} karakter)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // 55, 56, 57: Tombol Submit dengan Dialog Konfirmasi & Loading Indicator
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.indigo.shade800,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            onPressed: _isFormLoading ? null : _submitWithConfirmation,
                            child: _isFormLoading
                                ? const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        ),
                                      ),
                                      SizedBox(width: 12),
                                      Text(
                                        '57. Menyimpan (Loading)...',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.save_rounded),
                                      SizedBox(width: 8),
                                      Text(
                                        '55 & 56. Simpan (Dialog & SnackBar)',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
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

              // ==========================================================
              // KARTU HASIL DATA TERSIMPAN (SETELAH FORM VALID & LOADING)
              // ==========================================================
              if (_savedData != null) ...[
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.indigo, width: 1.5),
                  ),
                  color: Colors.indigo.shade50,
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
                                Icon(Icons.task_alt, color: Colors.indigo, size: 22),
                                SizedBox(width: 8),
                                Text(
                                  'Data Tersimpan (Validasi Sukses)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.5,
                                    color: Colors.indigo,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              tooltip: '56. Hapus Data (AlertDialog)',
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: _showDeleteConfirmationDialog,
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        _buildDetailRow('Nama', _savedData!['nama']),
                        const SizedBox(height: 6),
                        _buildDetailRow('NIM', _savedData!['nim']),
                        const SizedBox(height: 6),
                        _buildDetailRow('Aktivitas', _savedData!['aktivitas']),
                        const SizedBox(height: 6),
                        _buildDetailRow(
                          'Waktu Simpan',
                          '${(_savedData!['waktu'] as DateTime).hour.toString().padLeft(2, '0')}:'
                          '${(_savedData!['waktu'] as DateTime).minute.toString().padLeft(2, '0')}:'
                          '${(_savedData!['waktu'] as DateTime).second.toString().padLeft(2, '0')} WIB',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // ==========================================================
              // 57. SIMULASI LOADING SINGKAT MANDIRI (CIRCULARPROGRESSINDICATOR)
              // ==========================================================
              Card(
                elevation: 2,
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
                          Icon(Icons.hourglass_top_rounded, color: Colors.indigo),
                          SizedBox(width: 8),
                          Text(
                            '57. Simulasi Loading Singkat Mandiri',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16),
                      const Text(
                        'Tekan tombol di bawah untuk menguji CircularProgressIndicator selama 1.8 detik:',
                        style: TextStyle(fontSize: 12.5, color: Colors.black87),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: _isQuickLoading
                            ? const Column(
                                children: [
                                  CircularProgressIndicator(
                                    color: Colors.indigo,
                                    strokeWidth: 3,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Memproses data server...',
                                    style: TextStyle(fontSize: 12, color: Colors.indigo),
                                  ),
                                ],
                              )
                            : OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.indigo,
                                  side: BorderSide(color: Colors.indigo.shade300),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                icon: const Icon(Icons.sync_rounded),
                                label: const Text('Jalankan Simulasi Loading'),
                                onPressed: _simulateQuickLoading,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ==========================================================
              // 58. PENJELASAN: KAPAN SNACKBAR LEBIH SESUAI DARIPADA DIALOG
              // ==========================================================
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.amber.shade400, width: 1.2),
                ),
                color: const Color(0xFFFFFDF5),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.psychology_alt_rounded, color: Colors.amber.shade900),
                          const SizedBox(width: 8),
                          Text(
                            '58. Kapan SnackBar Lebih Sesuai daripada Dialog?',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                              color: Colors.amber.shade900,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 18),
                      _buildComparisonTile(
                        icon: Icons.check_circle_outline,
                        iconColor: Colors.teal,
                        title: 'Kapan Menggunakan SnackBar:',
                        points: const [
                          'Umpan Balik Non-Intrusif: Memberikan notifikasi singkat tanpa menghentikan atau mengganggu alur interaksi pengguna.',
                          'Sifat Transien (Hilang Otomatis): Menghilang sendiri setelah beberapa detik tanpa mewajibkan pengguna menekan tombol apapun.',
                          'Aksi Opsional Ringan: Menyediakan satu tindakan cepat pelengkap (seperti tombol "UNDO" atau "TUTUP").',
                          'Contoh Kasus: "Data berhasil disimpan", "Tautan disalin ke clipboard", "Perubahan tersimpan otomatis".',
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildComparisonTile(
                        icon: Icons.priority_high_rounded,
                        iconColor: Colors.redAccent,
                        title: 'Kapan Dialog Lebih Sesuai:',
                        points: const [
                          'Aksi Kritis / Destruktif: Membutuhkan persetujuan tegas dari pengguna (misal menghapus akun, membatalkan transaksi).',
                          'Sifat Modal (Memblokir Alur): Menahan seluruh interaksi layar di latar belakang sampai user mengambil keputusan (OK / Batal).',
                          'Informasi Mendesak: Peringatan error fatal atau permintaan izin sistem yang wajib dibaca pengguna.',
                          'Contoh Kasus: "Hapus data permanen?", "Keluar tanpa menyimpan?", "Izinkan akses lokasi?".',
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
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

  Widget _buildComparisonTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required List<String> points,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: iconColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                  color: iconColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...points.map(
            (point) => Padding(
              padding: const EdgeInsets.only(bottom: 5.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(
                      point,
                      style: const TextStyle(fontSize: 12, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}





