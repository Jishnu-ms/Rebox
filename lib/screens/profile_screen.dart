import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileScreen extends StatelessWidget {
  final User? user;
  const ProfileScreen({super.key, this.user});

  Widget _buildReportList(String title, String collectionName) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(collectionName)
          .where('userId', isEqualTo: user?.uid)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Text("No $title reports submitted.");
        }

        return ListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            String displayTitle = '';
            String displayDate = '';
            String displayCategory = '-';

            switch (collectionName) {
              case 'missing_items':
                displayTitle = data['itemName'] ?? 'Unnamed';
                displayDate = data['dateLost'] ?? '-';
                displayCategory = data['category'] ?? '-';
                break;
              case 'missingPersons':
                displayTitle = data['name'] ?? 'Unnamed';
                displayDate = data['lastSeenDate'] ?? '-';
                displayCategory = data['gender'] ?? '-';
                break;
              case 'receivedItems':
                displayTitle = data['itemName'] ?? 'Unnamed';
                displayDate = data['dateFound'] ?? '-';
                displayCategory = data['category'] ?? '-';
                break;
              case 'personSightings':
                displayTitle = data['name'] ?? 'Unnamed';
                displayDate = data['sightingDate'] ?? '-';
                displayCategory = '-';
                break;
            }

            return Card(
              margin: const EdgeInsets.symmetric(vertical: 5),
              child: ListTile(
                title: Text(displayTitle),
                subtitle: Text("Category: $displayCategory\nDate: $displayDate"),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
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
            const SizedBox(height: 20),
            Text("Name: ${user?.displayName ?? 'Not set'}",
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            Text("Email: ${user?.email ?? 'Not set'}",
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),

            const Divider(thickness: 1.2),
            const SizedBox(height: 10),

            // const Text("Your Reports",
            //     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            // const SizedBox(height: 10),

            // const Text("Missing Items",
            //     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            // _buildReportList("Missing Item", "missing_items"),
            // const SizedBox(height: 10),

            // const Text("Missing Persons",
            //     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            // _buildReportList("Missing Person", "missingPersons"),
            // const SizedBox(height: 10),

            // const Text("Received Items",
            //     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            // _buildReportList("Received Item", "receivedItems"),
            // const SizedBox(height: 10),

            // const Text("Person Sightings",
            //     style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            // _buildReportList("Sighting", "personSightings"),
            // const SizedBox(height: 20),

            Center(
              child: ElevatedButton(
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding:
                      const EdgeInsets.symmetric(vertical: 15, horizontal: 40),
                ),
                child: const Text("Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
