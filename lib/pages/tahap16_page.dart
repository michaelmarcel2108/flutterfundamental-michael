import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../widgets/widgets.dart';

/// ============================================================================
/// TAHAP 16: DEBUGGING & PENANGANAN ERROR UMUM FLUTTER (KASUS A - D)
/// ============================================================================
/// - Kasus A: RenderFlex overflow pada Row dengan teks panjang
/// - Kasus B: Vertical viewport was given unbounded height (ListView dalam Column)
/// - Kasus C: Keyboard overflow pada form dekat bagian bawah layar
/// - Kasus D: Navigasi ganda (double push route) & pencegahannya
class Tahap16Page extends StatelessWidget {
  const Tahap16Page({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        drawer: const AppDrawer(currentTahap: 16),
        // Default true: body menyesuaikan area saat keyboard virtual muncul (Kasus C)
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: const Text('Debugging Kasus A–D'),
          backgroundColor: Colors.indigo.shade800,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            isScrollable: false,
            indicatorColor: Colors.amberAccent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.text_fields), text: 'Kasus A'),
              Tab(icon: Icon(Icons.view_list), text: 'Kasus B'),
              Tab(icon: Icon(Icons.keyboard), text: 'Kasus C'),
              Tab(icon: Icon(Icons.layers), text: 'Kasus D'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _KasusARowOverflowTab(),
            _KasusBUnboundedHeightTab(),
            _KasusCKeyboardOverflowTab(),
            _KasusDDoubleNavigationTab(),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// KASUS A: RenderFlex Overflow pada Row dengan Teks Panjang
// ============================================================================
enum _RowFixStrategy { overflow, expanded, flexible, wrap }

class _KasusARowOverflowTab extends StatefulWidget {
  const _KasusARowOverflowTab();

  @override
  State<_KasusARowOverflowTab> createState() => _KasusARowOverflowTabState();
}

class _KasusARowOverflowTabState extends State<_KasusARowOverflowTab> {
  _RowFixStrategy _strategy = _RowFixStrategy.expanded;

  static const String _longText =
      '$studentId - $studentName - teks sangat panjang untuk menguji '
      'bagaimana Row menangani batas lebar layar pada perangkat compact.';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Kasus A • RenderFlex Overflow pada Row',
            subtitle: 'TRPL Universitas Pendidikan Ganesha',
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Expanded'),
                selected: _strategy == _RowFixStrategy.expanded,
                onSelected: (_) =>
                    setState(() => _strategy = _RowFixStrategy.expanded),
              ),
              ChoiceChip(
                label: const Text('Flexible'),
                selected: _strategy == _RowFixStrategy.flexible,
                onSelected: (_) =>
                    setState(() => _strategy = _RowFixStrategy.flexible),
              ),
              ChoiceChip(
                label: const Text('Wrap'),
                selected: _strategy == _RowFixStrategy.wrap,
                onSelected: (_) =>
                    setState(() => _strategy = _RowFixStrategy.wrap),
              ),
              ChoiceChip(
                label: const Text('Simulasi Error'),
                selectedColor: Colors.red.shade100,
                selected: _strategy == _RowFixStrategy.overflow,
                onSelected: (_) =>
                    setState(() => _strategy = _RowFixStrategy.overflow),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: _strategy == _RowFixStrategy.overflow
                    ? Colors.redAccent
                    : Colors.teal.withValues(alpha: 0.45),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _buildDemoRow(),
            ),
          ),
          const SizedBox(height: 14),
          _ExplanationCard(
            title: _strategy == _RowFixStrategy.overflow
                ? 'Penyebab Error (Unconstrained Text di Row)'
                : 'Mengapa Solusi Bekerja?',
            color: _strategy == _RowFixStrategy.overflow
                ? Colors.red.shade50
                : Colors.indigo.shade50,
            accentColor: _strategy == _RowFixStrategy.overflow
                ? Colors.red.shade800
                : Colors.indigo.shade800,
            points: _getExplanationPoints(),
          ),
        ],
      ),
    );
  }

  Widget _buildDemoRow() {
    switch (_strategy) {
      case _RowFixStrategy.overflow:
        // Sengaja memicu RenderFlex overflow saat mode simulasi dipilih
        return const Row(
          children: [
            Icon(Icons.info, color: Colors.redAccent),
            SizedBox(width: 8),
            Text(_longText),
          ],
        );
      case _RowFixStrategy.expanded:
        return const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info, color: Colors.indigo),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                _longText,
                style: TextStyle(fontSize: 14, height: 1.35),
              ),
            ),
          ],
        );
      case _RowFixStrategy.flexible:
        return const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info, color: Colors.teal),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                _longText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, height: 1.35),
              ),
            ),
          ],
        );
      case _RowFixStrategy.wrap:
        return const Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(Icons.info, color: Colors.deepPurple),
            Text(
              _longText,
              style: TextStyle(fontSize: 14, height: 1.35),
            ),
          ],
        );
    }
  }

  List<String> _getExplanationPoints() {
    switch (_strategy) {
      case _RowFixStrategy.overflow:
        return const [
          'Row memberi batas lebar tak terbatas (unbounded width) pada anak non-flex seperti Text.',
          'Akibatnya Text merender satu baris selebar teks aslinya hingga menembus tepi layar dan muncul RenderFlex overflowed.',
        ];
      case _RowFixStrategy.expanded:
        return const [
          'Expanded memberi Text constraint lebar maksimum sebesar sisa ruang Row setelah dikurangi Icon dan SizedBox.',
          'Karena kini punya batas lebar pasti (bounded), Text otomatis melakukan line-wrap ke bawah tanpa overflow.',
        ];
      case _RowFixStrategy.flexible:
        return const [
          'Flexible membatasi lebar maksimum Text tanpa memaksanya mengisi sisa ruang bila teks pendek.',
          'Dipadukan dengan maxLines + TextOverflow.ellipsis, teks panjang terpotong rapi dengan "...".',
        ];
      case _RowFixStrategy.wrap:
        return const [
          'Wrap mengalirkan widget anak ke baris baru secara otomatis saat ruang horizontal habis.',
          'Cocok untuk deretan badge/chip/tag atau teks yang boleh turun di bawah ikon.',
        ];
    }
  }
}

// ============================================================================
// KASUS B: Vertical Viewport Was Given Unbounded Height
// ============================================================================
enum _ListFixMode { expanded, shrinkWrap, triggerError }

class _KasusBUnboundedHeightTab extends StatefulWidget {
  const _KasusBUnboundedHeightTab();

  @override
  State<_KasusBUnboundedHeightTab> createState() =>
      _KasusBUnboundedHeightTabState();
}

class _KasusBUnboundedHeightTabState extends State<_KasusBUnboundedHeightTab> {
  _ListFixMode _mode = _ListFixMode.expanded;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Kasus B • Unbounded Height',
            subtitle: 'ListView di dalam Column',
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Solusi: Expanded'),
                selected: _mode == _ListFixMode.expanded,
                onSelected: (_) =>
                    setState(() => _mode = _ListFixMode.expanded),
              ),
              ChoiceChip(
                label: const Text('Solusi: shrinkWrap'),
                selected: _mode == _ListFixMode.shrinkWrap,
                onSelected: (_) =>
                    setState(() => _mode = _ListFixMode.shrinkWrap),
              ),
              ChoiceChip(
                label: const Text('Simulasi Error'),
                selectedColor: Colors.red.shade100,
                selected: _mode == _ListFixMode.triggerError,
                onSelected: (_) =>
                    setState(() => _mode = _ListFixMode.triggerError),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_mode == _ListFixMode.expanded) ...[
            Expanded(
              child: ListView.separated(
                itemCount: fallbackCourses.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  if (index == fallbackCourses.length) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: _ExplanationCard(
                        title: 'Mengapa Expanded Bekerja?',
                        color: Color(0xFFEEF2FF),
                        accentColor: Colors.indigo,
                        points: [
                          'Column memberi tinggi tak terbatas (infinity) kepada anak biasa, sedangkan ListView ingin mengisi seluruh tinggi yang tersedia.',
                          'Expanded membagi sisa tinggi layar yang terbatas kepada ListView sehingga viewport memiliki batas tinggi yang valid dan dapat di-scroll.',
                        ],
                      ),
                    );
                  }
                  final course = fallbackCourses[index];
                  return _CourseRowTile(course: course);
                },
              ),
            ),
          ] else if (_mode == _ListFixMode.shrinkWrap) ...[
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: fallbackCourses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final course = fallbackCourses[index];
                        return _CourseRowTile(course: course);
                      },
                    ),
                    const SizedBox(height: 12),
                    const _ExplanationCard(
                      title: 'Mengapa shrinkWrap + NeverScrollableScrollPhysics Bekerja?',
                      color: Color(0xFFE6FFFA),
                      accentColor: Colors.teal,
                      points: [
                        'shrinkWrap: true meminta ListView menghitung tinggi total sesuai isi itemnya saja (bukan infinity).',
                        'Cocok untuk daftar pendek di dalam SingleChildScrollView; untuk list panjang tetap utamakan Expanded agar performa lazy-loading terjaga.',
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ] else ...[
            // Sengaja mereproduksi error "Vertical viewport was given unbounded height."
            // saat pengguna memilih mode Simulasi Error untuk bukti praktikum.
            const _ExplanationCard(
              title: 'Error Asli: Vertical viewport was given unbounded height',
              color: Color(0xFFFFEBEE),
              accentColor: Colors.red,
              points: [
                'ListView di bawah ini diletakkan langsung di dalam Column tanpa Expanded/SizedBox/shrinkWrap.',
                'Lihat konsol debug untuk pesan: "Vertical viewport was given unbounded height."',
              ],
            ),
            const SizedBox(height: 8),
            ListView.builder(
              itemCount: 3,
              itemBuilder: (_, index) => ListTile(title: Text('Item $index')),
            ),
          ],
        ],
      ),
    );
  }
}

class _CourseRowTile extends StatelessWidget {
  final Map<String, dynamic> course;

  const _CourseRowTile({required this.course});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.indigo.shade100,
          child: Text(
            course['code'].toString().replaceAll('MOB', ''),
            style: const TextStyle(
              color: Colors.indigo,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(course['title'].toString()),
        subtitle: Text('${course['credits']} SKS • ${course['status']}'),
      ),
    );
  }
}

// ============================================================================
// KASUS C: Keyboard Overflow pada Form Dekat Bagian Bawah Layar
// ============================================================================
class _KasusCKeyboardOverflowTab extends StatefulWidget {
  const _KasusCKeyboardOverflowTab();

  @override
  State<_KasusCKeyboardOverflowTab> createState() =>
      _KasusCKeyboardOverflowTabState();
}

class _KasusCKeyboardOverflowTabState extends State<_KasusCKeyboardOverflowTab> {
  bool _useFix = true;
  bool _simulateKeyboard = false;
  final TextEditingController _nameController =
      TextEditingController(text: studentName);
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Gunakan tinggi keyboard asli jika terbuka, atau simulasi 260dp saat diuji di desktop/web
    final double realInsets = MediaQuery.viewInsetsOf(context).bottom;
    final double simulatedInset = _simulateKeyboard ? 260.0 : 0.0;
    final double effectiveInset = realInsets > 0 ? realInsets : simulatedInset;

    final formFields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'Nama Mahasiswa',
            prefixIcon: Icon(Icons.person),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _noteController,
          decoration: const InputDecoration(
            labelText: 'Catatan Praktikum',
            hintText: 'Ketuk untuk membuka keyboard...',
            prefixIcon: Icon(Icons.edit_note),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo.shade800,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () {
            FocusScope.of(context).unfocus();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Form berhasil disimpan dan tetap dapat diakses!'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          icon: const Icon(Icons.save),
          label: const Text('Simpan Form'),
        ),
      ],
    );

    final controls = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilterChip(
          label: Text(_useFix ? 'Mode: Diperbaiki (Scroll)' : 'Mode: Tanpa Scroll'),
          selected: _useFix,
          onSelected: (val) => setState(() => _useFix = val),
        ),
        FilterChip(
          label: Text(
            _simulateKeyboard ? 'Keyboard Simulasi: ON' : 'Keyboard Simulasi: OFF',
          ),
          selected: _simulateKeyboard,
          onSelected: (val) => setState(() => _simulateKeyboard = val),
        ),
      ],
    );

    return Column(
      children: [
        Expanded(
          child: _useFix
              ? SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const IdentityBanner(
                        title: 'Kasus C • Keyboard Overflow',
                        subtitle: 'SingleChildScrollView + resizeToAvoidBottomInset',
                      ),
                      const SizedBox(height: 12),
                      controls,
                      const SizedBox(height: 16),
                      const _ExplanationCard(
                        title: 'Mengapa Form Tetap Dapat Diakses?',
                        color: Color(0xFFEEF2FF),
                        accentColor: Colors.indigo,
                        points: [
                          'Scaffold menggunakan resizeToAvoidBottomInset: true sehingga area body menyusut saat keyboard muncul.',
                          'Membungkus isi dengan SingleChildScrollView membuat user tetap bisa men-scroll field dan tombol Simpan tanpa bottom overflow.',
                        ],
                      ),
                      const SizedBox(height: 180),
                      formFields,
                      // Ruang ekstra bila keyboard simulasi aktif di desktop/web
                      if (_simulateKeyboard && realInsets == 0)
                        const SizedBox(height: 24),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const IdentityBanner(
                        title: 'Kasus C • Tanpa Scroll (Berisiko Overflow)',
                        subtitle: 'Aktifkan Keyboard Simulasi untuk melihat overflow',
                        primaryColor: Color(0xFF7F1D1D),
                      ),
                      const SizedBox(height: 12),
                      controls,
                      const Spacer(),
                      formFields,
                    ],
                  ),
                ),
        ),
        // Overlay keyboard simulasi saat menguji di desktop/browser
        if (effectiveInset > 0 && realInsets == 0)
          Container(
            height: simulatedInset,
            width: double.infinity,
            color: Colors.blueGrey.shade900,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.keyboard, color: Colors.white70, size: 36),
                const SizedBox(height: 8),
                const Text(
                  'Simulasi Keyboard Virtual (260 dp)',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => _simulateKeyboard = false),
                  child: const Text(
                    'Tutup Keyboard',
                    style: TextStyle(color: Colors.amberAccent),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ============================================================================
// KASUS D: Navigasi Ganda (Double Push Route) & Pencegahannya
// ============================================================================
class _KasusDDoubleNavigationTab extends StatefulWidget {
  const _KasusDDoubleNavigationTab();

  @override
  State<_KasusDDoubleNavigationTab> createState() =>
      _KasusDDoubleNavigationTabState();
}

class _KasusDDoubleNavigationTabState extends State<_KasusDDoubleNavigationTab> {
  int _pushCount = 0;
  bool _isNavigating = false;
  DateTime? _lastTapTime;

  void _pushWithoutGuard() {
    _pushCount++;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _CaseDDetailPage(
          pushNumber: _pushCount,
          guarded: false,
        ),
      ),
    );
    setState(() {});
  }

  void _simulateDoubleTapWithoutGuard() {
    // Mendorong dua route berturut-turut seperti user menekan cepat 2x
    _pushWithoutGuard();
    _pushWithoutGuard();
  }

  Future<void> _pushWithGuard() async {
    final now = DateTime.now();
    // Guard 1: Debounce 500ms terhadap tap beruntun
    if (_lastTapTime != null &&
        now.difference(_lastTapTime!) < const Duration(milliseconds: 500)) {
      return;
    }
    // Guard 2: Lock boolean selama route sedang aktif/transisi
    if (_isNavigating) return;

    _lastTapTime = now;
    setState(() {
      _isNavigating = true;
      _pushCount++;
    });

    try {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _CaseDDetailPage(
            pushNumber: _pushCount,
            guarded: true,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Kasus D • Navigasi Ganda',
            subtitle: 'Mencegah double push & aksi ganda',
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Total Route Pernah Di-push: $_pushCount',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade800,
                      side: BorderSide(color: Colors.red.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: _simulateDoubleTapWithoutGuard,
                    icon: const Icon(Icons.warning_amber_rounded),
                    label: const Text('Simulasi Double-Tap (Tanpa Guard → 2x Push)'),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade800,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _isNavigating ? null : _pushWithGuard,
                    icon: _isNavigating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.verified_user),
                    label: Text(
                      _isNavigating
                          ? 'Sedang Navigasi...'
                          : 'Buka Detail (Dengan Guard + Lock)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const _ExplanationCard(
            title: 'Cara Mencegah Navigasi & Aksi Ganda di Kasus Nyata',
            color: Color(0xFFEEF2FF),
            accentColor: Colors.indigo,
            points: [
              '1. Flag / Lock state (_isNavigating): set true sebelum await Navigator.push(...), disable tombol (onPressed: null), lalu reset di finally.',
              '2. Debounce / Throttle timestamp: abaikan tap kedua jika jaraknya < 400–500 ms dari tap sebelumnya.',
              '3. Idempotency & backend lock: untuk aksi pembayaran/submit form, disable tombol + tampilkan loading indicator + kirim idempotency key ke server.',
              '4. Routing deklaratif (named route / GoRouter): hindari push berulang ke path yang sama bila sudah berada di route tersebut.',
            ],
          ),
        ],
      ),
    );
  }
}

class _CaseDDetailPage extends StatelessWidget {
  final int pushNumber;
  final bool guarded;

  const _CaseDDetailPage({
    required this.pushNumber,
    required this.guarded,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Route #$pushNumber'),
        backgroundColor: guarded ? Colors.teal.shade700 : Colors.red.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              guarded ? Icons.check_circle : Icons.layers,
              size: 64,
              color: guarded ? Colors.teal : Colors.red,
            ),
            const SizedBox(height: 14),
            Text(
              guarded
                  ? 'Dibuka dengan Guard (1x Push Aman)'
                  : 'Route Tanpa Guard (#$pushNumber)',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              '$studentId - $studentName',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Kembali (Pop 1 Route)'),
            ),
            if (!guarded) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
                icon: const Icon(Icons.home),
                label: const Text('Kembali ke Halaman Awal (popUntil)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// Reusable Widget: Kartu Penjelasan Error & Solusi
// ============================================================================
class _ExplanationCard extends StatelessWidget {
  final String title;
  final Color color;
  final Color accentColor;
  final List<String> points;

  const _ExplanationCard({
    required this.title,
    required this.color,
    required this.accentColor,
    required this.points,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb_outline, color: accentColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...points.map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '• $point',
                  style: const TextStyle(fontSize: 12.5, height: 1.35),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
