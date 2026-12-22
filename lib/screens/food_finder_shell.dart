import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import 'food_catalog_screen.dart';
import 'food_home_screen.dart';
import 'food_profile_screen.dart';
import 'saved_food_list_screen.dart';

/// Responsive Navigation Shell untuk Project UTS FoodFinder.
/// Compact (< 600dp) memakai NavigationBar; Medium/Expanded (>= 600dp) memakai NavigationRail.
class FoodFinderShell extends StatefulWidget {
  const FoodFinderShell({super.key});

  @override
  State<FoodFinderShell> createState() => _FoodFinderShellState();
}

class _FoodFinderShellState extends State<FoodFinderShell> {
  int _selectedIndex = 0;

  static const _titles = [
    'FoodFinder',
    'Katalog Kuliner',
    'Kuliner Tersimpan',
    'Profil & Info',
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 600;
    final savedCount = context.watch<FoodProvider>().savedMeals.length;

    final pages = [
      FoodHomeScreen(
        onOpenCatalog: () => setState(() => _selectedIndex = 1),
        onOpenSaved: () => setState(() => _selectedIndex = 2),
      ),
      const FoodCatalogScreen(),
      const SavedFoodListScreen(),
      const FoodProfileScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          IconButton(
            tooltip: 'Muat ulang data',
            onPressed: () => context.read<FoodProvider>().initialize(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: useRail
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (i) =>
                      setState(() => _selectedIndex = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Home'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.restaurant_menu_outlined),
                      selectedIcon: Icon(Icons.restaurant_menu),
                      label: Text('Katalog'),
                    ),
                    NavigationRailDestination(
                      icon: Badge(
                        label: Text('$savedCount'),
                        isLabelVisible: savedCount > 0,
                        child: const Icon(Icons.favorite_outline),
                      ),
                      selectedIcon: Badge(
                        label: Text('$savedCount'),
                        isLabelVisible: savedCount > 0,
                        child: const Icon(Icons.favorite),
                      ),
                      label: const Text('Tersimpan'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.person_outline),
                      selectedIcon: Icon(Icons.person),
                      label: Text('Profil'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages[_selectedIndex]),
              ],
            )
          : pages[_selectedIndex],
      bottomNavigationBar: useRail
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.restaurant_menu_outlined),
                  selectedIcon: Icon(Icons.restaurant_menu),
                  label: 'Katalog',
                ),
                NavigationDestination(
                  icon: Badge(
                    label: Text('$savedCount'),
                    isLabelVisible: savedCount > 0,
                    child: const Icon(Icons.favorite_outline),
                  ),
                  selectedIcon: Badge(
                    label: Text('$savedCount'),
                    isLabelVisible: savedCount > 0,
                    child: const Icon(Icons.favorite),
                  ),
                  label: 'Tersimpan',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
    );
  }
}
