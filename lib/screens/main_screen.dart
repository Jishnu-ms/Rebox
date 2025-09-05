import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'reports_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  final User? user;
  const MainScreen({super.key, this.user});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 1; // default to Home

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      ReportsScreen(initialTab: 0), // By Me
      ReportsScreen(initialTab: 1), // By Others
      ReportsScreen(initialTab: 2), // Resolved
      HomeScreen(user: widget.user),
      ProfileScreen(user: widget.user),
    ];
  }

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "By Me"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "By Others"),
          BottomNavigationBarItem(icon: Icon(Icons.check_circle), label: "Resolved"),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.account_circle), label: "Profile"),
        ],
      ),
    );
  }
}
