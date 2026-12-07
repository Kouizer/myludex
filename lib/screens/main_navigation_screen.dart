import 'package:material_ui/material_ui.dart';

import '../core/constants/app_colors.dart';
import 'collections_screen.dart';
import 'all_games_screen.dart';
import 'settings_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const CollectionsScreen(),
    const AllGamesScreen(),
    const SettingsScreen(),
  ];

  final List<String> _titles = ['Koleksiyonlar', 'Tüm Oyunlar', 'Ayarlar'];

  @override
  Widget build(BuildContext context) {
    // Ekran genişliği 800'den büyükse masaüstü (Windows) moduna geç
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      // Masaüstünde AppBar'a gerek yok, mobilde başlık gösterelim
      appBar: isDesktop
          ? null
          : AppBar(
              title: Text(_titles[_selectedIndex]),
              centerTitle: true,
              backgroundColor: AppColors.surface,
            ),
      body: Row(
        children: [
          // Sadece masaüstünde sol menüyü göster
          if (isDesktop)
            NavigationRail(
              backgroundColor: AppColors.surface,
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              labelType: NavigationRailLabelType.all,
              selectedIconTheme: const IconThemeData(color: AppColors.primary),
              selectedLabelTextStyle: const TextStyle(color: AppColors.primary),
              unselectedIconTheme: const IconThemeData(
                color: AppColors.textSecondary,
              ),
              unselectedLabelTextStyle: const TextStyle(
                color: AppColors.textSecondary,
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.collections_bookmark_outlined),
                  selectedIcon: Icon(Icons.collections_bookmark),
                  label: Text('Koleksiyonlar'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.sports_esports_outlined),
                  selectedIcon: Icon(Icons.sports_esports),
                  label: Text('Oyunlar'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: Text('Ayarlar'),
                ),
              ],
            ),

          // Seçilen ekranı geri kalan alana yay
          Expanded(child: _screens[_selectedIndex]),
        ],
      ),

      // Sadece mobilde alt menüyü göster
      bottomNavigationBar: isDesktop
          ? null
          : BottomNavigationBar(
              backgroundColor: AppColors.surface,
              currentIndex: _selectedIndex,
              onTap: (int index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              selectedItemColor: AppColors.primary,
              unselectedItemColor: AppColors.textSecondary,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.collections_bookmark_outlined),
                  activeIcon: Icon(Icons.collections_bookmark),
                  label: 'Koleksiyonlar',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.sports_esports_outlined),
                  activeIcon: Icon(Icons.sports_esports),
                  label: 'Oyunlar',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.settings_outlined),
                  activeIcon: Icon(Icons.settings),
                  label: 'Ayarlar',
                ),
              ],
            ),
    );
  }
}
