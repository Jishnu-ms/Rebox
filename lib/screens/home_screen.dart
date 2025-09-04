import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:missing_found_app/screens/profile_screen.dart';
import 'package:missing_found_app/screens/reports_screen.dart';

// Import other screens...
import 'add_missing_item_screen.dart';
import 'add_missing_person_screen.dart';
import 'add_received_item_screen.dart';
import 'report_sighting_screen.dart';
import 'categories_screen.dart';

class HomeScreen extends StatelessWidget {
  final User? user;
  const HomeScreen({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.teal,
        title: Text(
          "Welcome, ${user?.displayName ?? 'User'}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DashboardButton(
            title: "Add Missing Item",
            icon: Icons.inventory_2_rounded,
            color1: Colors.teal,
            color2: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddMissingItemScreen()),
              );
            },
          ),
          DashboardButton(
            title: "Add Missing Person",
            icon: Icons.person_add_alt_1_rounded,
            color1: Colors.orange,
            color2: Colors.deepOrange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddMissingPersonScreen()),
              );
            },
          ),
          DashboardButton(
            title: "Add Received Item",
            icon: Icons.inventory_sharp,
            color1: Colors.blue,
            color2: Colors.indigo,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddReceivedItemScreen()),
              );
            },
          ),
          DashboardButton(
            title: "Report Person Sighting",
            icon: Icons.remove_red_eye_rounded,
            color1: Colors.purple,
            color2: Colors.deepPurple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ReportSightingScreen()),
              );
            },
          ),

          DashboardButton(
  title: "View Reports",
  icon: Icons.report_gmailerrorred_rounded,
  color1: Colors.teal,
  color2: Colors.green,
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ReportsScreen()),
    );
  },
),


          DashboardButton(
  title: "Profile",
  icon: Icons.account_circle_rounded,
  color1: Colors.teal.shade400,
  color2: Colors.teal.shade700,
  onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(user: user),
      ),
    );
  },
),

        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.teal,
        icon: const Icon(Icons.category),
        label: const Text("Categories"),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CategoriesScreen()),
          );
        },
      ),
    );
  }
}


// 🔹 Reusable Dashboard Button (full-width, rounded, modern)
class DashboardButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color1;
  final Color color2;
  final VoidCallback onTap;

  const DashboardButton({
    super.key,
    required this.title,
    required this.icon,
    required this.color1,
    required this.color2,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color1, color2],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: color1.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(2, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, size: 32, color: Colors.white),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
