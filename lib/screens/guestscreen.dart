// File: guest_reports_screen.dart
import 'package:flutter/material.dart';
import 'registration_screen.dart';
import 'reports_screen.dart';

class GuestReportsScreen extends StatelessWidget {
  const GuestReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const ReportsScreen(
          initialTab: 1, // Load "By Others" tab directly
        ),
        Positioned(
          top: 16,
          right: 16,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey[300],
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegistrationScreen()),
              );
            },
            child: const Text("Register"),
          ),
        ),
      ],
    );
  }
}
