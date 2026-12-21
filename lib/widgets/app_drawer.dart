import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../pages/pages.dart';
import '../screens/course_explorer_v2_shell.dart';
import '../screens/state_lab_screen.dart';

// ============================================================================
// APP DRAWER (NAVIGASI SELURUH TAHAP PRAKTIKUM)
// ============================================================================

class AppDrawer extends StatelessWidget {
  final int currentTahap;
  const AppDrawer({super.key, required this.currentTahap});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal.shade800, Colors.indigo.shade800],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.school, color: Colors.indigo, size: 28),
                ),
                const SizedBox(height: 10),
                Text(
                  studentName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                Text(
                  'NIM: $studentId',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'TRPL Undiksha - Mobile',
                    style: TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.warning_amber_rounded,
              color: currentTahap == 1 ? Colors.blue : Colors.grey,
            ),
            title: const Text('Tahap 1: Pengamatan Layout'),
            subtitle: const Text('Overflow & Scrollable Fix'),
            selected: currentTahap == 1,
            selectedTileColor: Colors.blue.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 1) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap1Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.screen_search_desktop,
              color: currentTahap == 2 ? Colors.indigo : Colors.grey,
            ),
            title: const Text('Tahap 2: MediaQuery'),
            subtitle: const Text('Screen Size & Orientation'),
            selected: currentTahap == 2,
            selectedTileColor: Colors.indigo.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 2) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap2Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.view_quilt,
              color: currentTahap == 3 ? Colors.indigo : Colors.grey,
            ),
            title: const Text('Tahap 3: LayoutBuilder & Breakpoint'),
            subtitle: const Text('Compact, Medium, & Expanded'),
            selected: currentTahap == 3,
            selectedTileColor: Colors.indigo.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 3) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap3Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.view_week,
              color: currentTahap == 4 ? Colors.teal : Colors.grey,
            ),
            title: const Text('Tahap 4: Expanded, Flexible, & Wrap'),
            subtitle: const Text('Flex 2:1, Wrap Chips, & Overflow Analysis'),
            selected: currentTahap == 4,
            selectedTileColor: Colors.teal.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 4) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap4Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.grid_view_rounded,
              color: currentTahap == 5 ? Colors.deepOrange : Colors.grey,
            ),
            title: const Text('Tahap 5: GridView Responsif'),
            subtitle: const Text('1, 2, & 3 Kolom Berdasarkan Lebar Layar'),
            selected: currentTahap == 5,
            selectedTileColor: Colors.deepOrange.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 5) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap5Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.phonelink_setup_rounded,
              color: currentTahap == 6 ? Colors.purple : Colors.grey,
            ),
            title: const Text('Tahap 6: Scrollable & Keyboard'),
            subtitle: const Text('SingleChildScrollView & Keyboard Handling'),
            selected: currentTahap == 6,
            selectedTileColor: Colors.purple.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 6) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap6Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.navigation_rounded,
              color: currentTahap == 7 ? Colors.indigo : Colors.grey,
            ),
            title: const Text('Tahap 7: Navigator (Push & Pop)'),
            subtitle: const Text('Route Stack & AppBar Back Button'),
            selected: currentTahap == 7,
            selectedTileColor: Colors.indigo.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 7) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const HomePage()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.send_and_archive_rounded,
              color: currentTahap == 8 ? Colors.teal : Colors.grey,
            ),
            title: const Text('Tahap 8: Passing Data ke Detail'),
            subtitle: const Text('Constructor Passing & CourseDetailPage'),
            selected: currentTahap == 8,
            selectedTileColor: Colors.teal.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 8) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap8Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.keyboard_return_rounded,
              color: currentTahap == 9 ? Colors.pink : Colors.grey,
            ),
            title: const Text('Tahap 9: Returning Data (Pop Result)'),
            subtitle: const Text('Await Navigator.push & Pop Result true'),
            selected: currentTahap == 9,
            selectedTileColor: Colors.pink.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 9) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap9Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.tab_rounded,
              color: currentTahap == 10 ? Colors.indigo : Colors.grey,
            ),
            title: const Text('Tahap 10: NavigationBar (Bottom Nav)'),
            subtitle: const Text('Home, Courses, & Profile Destinations'),
            selected: currentTahap == 10,
            selectedTileColor: Colors.indigo.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 10) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap10Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.splitscreen_rounded,
              color: currentTahap == 11 ? Colors.teal : Colors.grey,
            ),
            title: const Text('Tahap 11: Adaptive Navigation'),
            subtitle: const Text('NavigationBar vs NavigationRail (< / >= 840 dp)'),
            selected: currentTahap == 11,
            selectedTileColor: Colors.teal.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 11) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap11Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.touch_app_rounded,
              color: currentTahap == 12 ? Colors.deepOrange : Colors.grey,
            ),
            title: const Text('Tahap 12: Button, InkWell, & Gesture'),
            subtitle: const Text('Tap, Favorite State, & Long Press Gesture'),
            selected: currentTahap == 12,
            selectedTileColor: Colors.deepOrange.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 12) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap12Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.assignment_turned_in_rounded,
              color: currentTahap == 13 ? Colors.teal : Colors.grey,
            ),
            title: const Text('Tahap 13: Form Input & Validasi'),
            subtitle: const Text('FormState, GlobalKey, & Comment Validator'),
            selected: currentTahap == 13,
            selectedTileColor: Colors.teal.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 13) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap13Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.notifications_active_rounded,
              color: currentTahap == 14 ? Colors.indigo : Colors.grey,
            ),
            title: const Text('Tahap 14: SnackBar, Dialog & Loading'),
            subtitle: const Text('SnackBar, AlertDialog, & CircularProgressIndicator'),
            selected: currentTahap == 14,
            selectedTileColor: Colors.indigo.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 14) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap14Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.stars_rounded,
              color: currentTahap == 15 ? Colors.indigo : Colors.grey,
            ),
            title: const Text('Tahap 15: Mini Project Explorer'),
            subtitle: const Text('Responsive Shell, Master-Detail & Integrasi'),
            selected: currentTahap == 15,
            selectedTileColor: Colors.indigo.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 15) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap15Page()),
                );
              }
            },
          ),
          ListTile(
            leading: Icon(
              Icons.bug_report_rounded,
              color: currentTahap == 16 ? Colors.indigo : Colors.grey,
            ),
            title: const Text('Tahap 16: Debugging Kasus A–D'),
            subtitle: const Text('Overflow, Unbounded, Keyboard & Double Nav'),
            selected: currentTahap == 16,
            selectedTileColor: Colors.indigo.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 16) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const Tahap16Page()),
                );
              }
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'PERTEMUAN 6 • STATE & ARCHITECTURE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
                letterSpacing: 0.5,
              ),
            ),
          ),
          ListTile(
            leading: Icon(
              Icons.rocket_launch_rounded,
              color: currentTahap == 60 ? Colors.indigo : Colors.grey,
            ),
            title: const Text('Course Explorer v2'),
            subtitle: const Text('Provider, Repository, Service & Model'),
            selected: currentTahap == 60,
            selectedTileColor: Colors.indigo.withValues(alpha: 0.1),
            onTap: () {
              Navigator.pop(context);
              if (currentTahap != 60) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CourseExplorerV2Shell(),
                  ),
                );
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.science_rounded, color: Colors.teal),
            title: const Text('State & Architecture Lab'),
            subtitle: const Text('Tahap 1–7 & Debugging State (Tahap 15)'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StateLabScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}

