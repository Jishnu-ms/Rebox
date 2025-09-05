import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'reports_screen.dart';
import 'profile_screen.dart';
import 'add_missing_item_screen.dart';
import 'add_missing_person_screen.dart';
import 'add_received_item_screen.dart';
import 'report_sighting_screen.dart';


class HomeScreen extends StatefulWidget {
  final User? user;
  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 3; // Home tab by default

  void _onNavTap(int index) {
    final user = widget.user;
    setState(() => _selectedIndex = index);

    switch (index) {
      case 0:
      case 1:
      case 2:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ReportsScreen()),
        );
        break;
      case 4:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => ProfileScreen(user: user)),
        );
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      DashboardItem(
        title: "Add Missing Item",
        icon: Icons.inventory_2_rounded,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMissingItemScreen()),
        ),
      ),
      DashboardItem(
        title: "Add Missing Person",
        icon: Icons.person_add_alt_1_rounded,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddMissingPersonScreen()),
        ),
      ),
      DashboardItem(
        title: "Add Received Item",
        icon: Icons.inventory_sharp,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddReceivedItemScreen()),
        ),
      ),
      DashboardItem(
        title: "Report Person Sighting",
        icon: Icons.remove_red_eye_rounded,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ReportSightingScreen()),
        ),
      ),
     
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.teal,
        title: Text(
          "Welcome, ${widget.user?.displayName ?? 'User'}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: buttons.length,
        itemBuilder: (context, index) {
          final item = buttons[index];
          return ModernDashboardCard(
            title: item.title,
            icon: item.icon,
            onTap: item.onTap,
          );
        },
      ),
    );
  }
}

// ================= Dashboard Item =================
class DashboardItem {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  DashboardItem({
    required this.title,
    required this.icon,
    required this.onTap,
  });
}

// ================= Modern Dashboard Card =================
class ModernDashboardCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const ModernDashboardCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  State<ModernDashboardCard> createState() => _ModernDashboardCardState();
}

class _ModernDashboardCardState extends State<ModernDashboardCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.teal.shade50, Colors.teal.shade100],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: _isPressed
              ? []
              : [
                  BoxShadow(
                    color: Colors.teal.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.teal.shade300,
              child: Icon(widget.icon, size: 28, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.black45),
          ],
        ),
      ),
    );
  }
}
