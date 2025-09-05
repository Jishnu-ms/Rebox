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
      bottomNavigationBar: _buildBottomNavBar(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _buildAddReportButton(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
         height: 120,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BottomAppBar(
       
          color: Colors.white,
          shape: const CircularNotchedRectangle(),
          notchMargin: 9,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(Icons.person, "By Me", 0),
              _buildNavItem(Icons.people, "By Others", 1),
              const SizedBox(width: 60), // space for FAB
              _buildNavItem(Icons.check_circle, "Resolved", 2),
              _buildNavItem(Icons.account_circle, "Profile", 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddReportButton() {
    return FloatingActionButton(
      backgroundColor: Colors.teal,
      onPressed: () => _onNavTap(3),
      child: const Icon(Icons.add, size: 25, color: Colors.white),
      elevation: 2,
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onNavTap(index),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isSelected ? Colors.teal : Colors.grey.shade600),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.teal : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
