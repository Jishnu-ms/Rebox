import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatelessWidget {
  final User? user;
  const ProfileScreen({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                child: Text(
                  user?.displayName != null
                      ? user!.displayName![0].toUpperCase()
                      : 'U',
                  style: const TextStyle(fontSize: 40),
                ),
              ),
            ),
            const SizedBox(height: 30),
            Text(
              "Name: ${user?.displayName ?? 'Not set'}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 15),
            Text(
              "Email: ${user?.email ?? 'Not set'}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 15),
            // Optional: Contact number if stored in Firestore
            // Text(
            //   "Contact: ${contactNumber ?? 'Not set'}",
            //   style: const TextStyle(fontSize: 18),
            // ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
                ),
                child: const Text("Logout"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
