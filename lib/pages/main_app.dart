import 'package:flutter/material.dart';
import '../widgets/rotating_logo.dart';
import '../widgets/background_container.dart';
import 'food_page.dart';
import 'drink_page.dart';
import 'profile_page.dart';
import 'favorites_page.dart';
import 'history_page.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const FoodPage(),
    const DrinkPage(),
    const FavoritesPage(),
    const HistoryPage(),
    const ProfilePage(),
  ];

  final List<String> _titles = [
    'Makanan',
    'Minuman',
    'Favorit',
    'Riwayat',
    'Profil',
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Container(
          margin: const EdgeInsets.all(8),
          child: const RotatingLogo(size: 32),
        ),
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            color: Color(0xFFFFF9E5),
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF004030),
        elevation: 0,
        actions: [],
      ),
      body: BackgroundContainer(
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: const Color(0xFF004030),
          unselectedItemColor: Colors.grey,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.restaurant),
              label: 'Makanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.local_drink),
              label: 'Minuman',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite),
              label: 'Favorit',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'Riwayat',
            ),
             BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}