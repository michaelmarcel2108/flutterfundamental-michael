import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/course_provider.dart';
import '../widgets/identity_banner.dart';

/// Lab Interaktif untuk Pertemuan 6:
/// - Tahap 1–3: Local vs Shared State, Prop Drilling & Lifting State Up
/// - Tahap 4–5: ValueNotifier & ChangeNotifier standalone
/// - Tahap 7: context.watch() vs context.read() vs Consumer
/// - Tahap 15: Debugging State Management (Kasus A–D)
class StateLabScreen extends StatelessWidget {
  const StateLabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('State & Architecture Lab'),
          backgroundColor: Colors.indigo.shade800,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            isScrollable: false,
            indicatorColor: Colors.amberAccent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'T1-T3'),
              Tab(text: 'T4-T5'),
              Tab(text: 'T7'),
              Tab(text: 'Debug'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _LocalAndLiftedStateTab(),
            _NotifierDemoTab(),
            _WatchReadConsumerTab(),
            _DebugStateTab(),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// TAB 1: TAHAP 1, 2, 3 (Local vs Shared, Prop Drilling, Lifting State Up)
// ============================================================================
class _LocalAndLiftedStateTab extends StatefulWidget {
  const _LocalAndLiftedStateTab();

  @override
  State<_LocalAndLiftedStateTab> createState() =>
      _LocalAndLiftedStateTabState();
}

class _LocalAndLiftedStateTabState extends State<_LocalAndLiftedStateTab> {
  // Local state (Tahap 1): hanya dipakai widget ini
  bool _showDetails = false;

  // Lifted state (Tahap 2 & 3): parent menjadi single source of truth bagi 2 child
  bool _liftedFavorite = false;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Tahap 1–3 • Local State & Lifting State Up',
            subtitle: 'Klasifikasi State & Single Source of Truth',
          ),
          const SizedBox(height: 14),
          const _LabInfoCard(
            title: 'Klasifikasi 5 State Course Explorer (Tahap 1)',
            lines: [
              'Show/hide detail lokal -> Local State (sementara, 1 widget).',
              'Tab aktif NavigationBar -> Local State (internal shell).',
              'Daftar favorites kursus -> Shared State (dibaca 4 screen).',
              'Data courses + loading/error -> Shared State (lintas Home/Courses).',
              'Status filter / pencarian -> Local State (khusus halaman katalog).',
            ],
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Demo Local State (setState)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tampilkan catatan detail'),
                    value: _showDetails,
                    onChanged: (val) => setState(() => _showDetails = val),
                  ),
                  if (_showDetails)
                    const Text(
                      'Local state cukup memakai setState() karena tidak ada '
                      'widget lain di luar card ini yang membutuhkan nilainya.',
                      style: TextStyle(fontSize: 12.5, color: Colors.black87),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Demo Lifting State Up (Tahap 2–3)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Parent memiliki _liftedFavorite, lalu mengirim data + callback '
                    'ke dua child widget agar selalu konsisten.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 10),
                  _LiftedChildCard(
                    label: 'Child 1: CourseListTile',
                    isFavorite: _liftedFavorite,
                    onToggle: () =>
                        setState(() => _liftedFavorite = !_liftedFavorite),
                  ),
                  const SizedBox(height: 8),
                  _LiftedChildCard(
                    label: 'Child 2: CourseSummaryBadge',
                    isFavorite: _liftedFavorite,
                    onToggle: () =>
                        setState(() => _liftedFavorite = !_liftedFavorite),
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

class _LiftedChildCard extends StatelessWidget {
  final String label;
  final bool isFavorite;
  final VoidCallback onToggle;

  const _LiftedChildCard({
    required this.label,
    required this.isFavorite,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isFavorite ? Colors.red.shade50 : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$label: ${isFavorite ? "Favorit" : "Biasa"}',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
          IconButton(
            onPressed: onToggle,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.redAccent : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAB 2: TAHAP 4 & 5 (ValueNotifier & ChangeNotifier)
// ============================================================================
class _DemoCounterNotifier extends ChangeNotifier {
  int count = 0;
  bool notifyEnabled = true;

  void increment() {
    count++;
    if (notifyEnabled) {
      notifyListeners();
    }
  }

  void setNotifyEnabled(bool value) {
    notifyEnabled = value;
    notifyListeners();
  }

  void reset() {
    count = 0;
    notifyListeners();
  }
}

class _NotifierDemoTab extends StatefulWidget {
  const _NotifierDemoTab();

  @override
  State<_NotifierDemoTab> createState() => _NotifierDemoTabState();
}

class _NotifierDemoTabState extends State<_NotifierDemoTab> {
  final ValueNotifier<int> _favoriteCounter = ValueNotifier<int>(0);
  final _DemoCounterNotifier _courseStateDemo = _DemoCounterNotifier();

  @override
  void dispose() {
    _favoriteCounter.dispose();
    _courseStateDemo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Tahap 4–5 • ValueNotifier & ChangeNotifier',
            subtitle: 'Pola listener tanpa setState() seluruh parent',
          ),
          const SizedBox(height: 14),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tahap 4: ValueNotifier + ValueListenableBuilder',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<int>(
                          valueListenable: _favoriteCounter,
                          builder: (_, value, _) => Text(
                            'Jumlah Favorit Simulasi: $value',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => _favoriteCounter.value++,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Tambah'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tahap 5: ChangeNotifier + notifyListeners()',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ListenableBuilder(
                    listenable: _courseStateDemo,
                    builder: (_, _) => Text(
                      'Nilai ChangeNotifier: ${_courseStateDemo.count}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton(
                        onPressed: _courseStateDemo.increment,
                        child: const Text('Increment + notifyListeners()'),
                      ),
                      OutlinedButton(
                        onPressed: _courseStateDemo.reset,
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _LabInfoCard(
            title: 'Perbandingan dengan setState()',
            lines: [
              'setState() me-rebuild seluruh StatefulWidget induk.',
              'ValueNotifier ideal untuk satu nilai sederhana.',
              'ChangeNotifier ideal untuk kumpulan state + method bisnis terpisah.',
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAB 3: TAHAP 7 (context.watch vs context.read vs Consumer)
// ============================================================================
class _WatchReadConsumerTab extends StatelessWidget {
  const _WatchReadConsumerTab();

  @override
  Widget build(BuildContext context) {
    final watchedProvider = context.watch<CourseProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Tahap 7 • watch() vs read() vs Consumer',
            subtitle: 'Membatasi rebuild & memisahkan action',
          ),
          const SizedBox(height: 14),
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'watch() - Jumlah Favorit Saat Ini: ${watchedProvider.favoriteCount}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Consumer<CourseProvider>(
                    builder: (_, provider, _) => Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: provider.favorites
                          .map((code) => Chip(label: Text(code)))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      // read() dipakai pada onPressed agar tidak mendaftarkan listener
                      context.read<CourseProvider>().toggleFavorite('MOB02');
                    },
                    icon: const Icon(Icons.favorite_rounded),
                    label: const Text('Toggle MOB02 via context.read()'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _LabInfoCard(
            title: 'Mengapa onPressed Memakai read()?',
            lines: [
              'watch() mendaftarkan widget sebagai listener untuk rebuild UI.',
              'Callback onPressed hanya memanggil action sesaat sehingga memakai read().',
              'Memakai watch() di dalam callback dapat memicu error assert di Provider.',
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// TAB 4: TAHAP 15 (Debugging State Management Kasus A–D)
// ============================================================================
class _DebugStateTab extends StatefulWidget {
  const _DebugStateTab();

  @override
  State<_DebugStateTab> createState() => _DebugStateTabState();
}

class _DebugStateTabState extends State<_DebugStateTab> {
  final _DemoCounterNotifier _buggyNotifier = _DemoCounterNotifier();
  String _caseBResult = 'Belum diuji';
  String _caseDStatus = 'Siap uji async + mounted check';
  bool _caseDRunning = false;

  @override
  void dispose() {
    _buggyNotifier.dispose();
    super.dispose();
  }

  void _triggerCaseBError() {
    // Builder berada di luar ChangeNotifierProvider baru -> kita demonstrasikan
    // dengan Navigator overlay/context baru tanpa provider lokal khusus
    try {
      Provider.of<_DemoCounterNotifier>(context, listen: false);
    } on ProviderNotFoundException catch (e) {
      setState(() {
        _caseBResult = 'Tertangkap ProviderNotFoundException:\n${e.runtimeType} '
            'karena widget berada di atas ChangeNotifierProvider.';
      });
    }
  }

  Future<void> _runCaseDAsync() async {
    setState(() {
      _caseDRunning = true;
      _caseDStatus = 'Menunggu proses async (800 ms)...';
    });
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return; // Guard penting Kasus D!
    setState(() {
      _caseDRunning = false;
      _caseDStatus = 'Selesai aman: mounted == true sebelum setState().';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const IdentityBanner(
            title: 'Tahap 15 • Debugging State Management',
            subtitle: 'Kasus A–D: Listener, Context, Service Error, Mounted',
            primaryColor: Color(0xFF1E293B),
          ),
          const SizedBox(height: 14),

          // Kasus A: Hapus notifyListeners() sementara
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kasus A: Lupa notifyListeners()',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Panggil notifyListeners()'),
                    value: _buggyNotifier.notifyEnabled,
                    onChanged: (val) => setState(() {
                      _buggyNotifier.setNotifyEnabled(val);
                    }),
                  ),
                  ListenableBuilder(
                    listenable: _buggyNotifier,
                    builder: (_, _) => Text(
                      'Nilai UI tampil: ${_buggyNotifier.count}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _buggyNotifier.increment,
                    child: const Text('Tambah Nilai'),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Jika dimatikan, angka internal bertambah tetapi UI tidak berubah '
                    'sampai notifyListeners() dipanggil lagi.',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Kasus B: ProviderNotFoundException
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kasus B: ProviderNotFoundException',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(_caseBResult, style: const TextStyle(fontSize: 12.5)),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _triggerCaseBError,
                    child: const Text('Simulasi Context Di Atas Provider'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Kasus C: Error dari CourseService
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kasus C: Simulasi Error CourseService',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Memicu error pada CourseProvider lalu kembali ke layar utama '
                    'untuk melihat tampilan Error State + tombol Coba Lagi.',
                    style: TextStyle(fontSize: 12.5),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      context
                          .read<CourseProvider>()
                          .loadCourses(simulateError: true);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.error_outline),
                    label: const Text('Picu Error & Lihat di Course Explorer'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Kasus D: Async + mounted check
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kasus D: Guard mounted Setelah Async',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(_caseDStatus, style: const TextStyle(fontSize: 12.5)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _caseDRunning ? null : _runCaseDAsync,
                    child: const Text('Uji Async + mounted'),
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

class _LabInfoCard extends StatelessWidget {
  final String title;
  final List<String> lines;

  const _LabInfoCard({
    required this.title,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: const Color(0xFFEEF2FF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.indigo.withValues(alpha: 0.25)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.indigo.shade900,
              ),
            ),
            const SizedBox(height: 6),
            ...lines.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• $line',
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
