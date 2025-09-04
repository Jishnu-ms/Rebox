import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  Widget _buildReportCard(Map<String, dynamic> data, String collectionName) {
    String title = '';
    String date = '';
    String category = data['category'] ?? '-';

    switch (collectionName) {
      case 'missing_items':
        title = data['itemName'] ?? 'Unnamed';
        date = data['dateLost'] ?? '-';
        break;
      case 'missingPersons':
        title = data['name'] ?? 'Unnamed';
        date = data['lastSeenDate'] ?? '-';
        category = data['gender'] ?? '-';
        break;
      case 'receivedItems':
        title = data['itemName'] ?? 'Unnamed';
        date = data['dateFound'] ?? '-';
        break;
      case 'personSightings':
        title = data['name'] ?? 'Unnamed';
        date = data['date'] ?? '-';
        break;
    }

    return Card(
      elevation: 3,
      shadowColor: Colors.grey.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text("Category: $category", style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 2),
            Text("Date: $date", style: const TextStyle(fontSize: 14)),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      ),
    );
  }

  Widget _buildCategorySection(String collectionName, String currentUserId) {
    String displayName = "";
    switch (collectionName) {
      case "missing_items":
        displayName = "Missing Items";
        break;
      case "missingPersons":
        displayName = "Missing Persons";
        break;
      case "receivedItems":
        displayName = "Received Items";
        break;
      case "personSightings":
        displayName = "Person Sightings";
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayName,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal),
        ),
        const SizedBox(height: 6),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection(collectionName)
              .where('userId', isEqualTo: currentUserId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text("No reports submitted.", style: TextStyle(fontSize: 14, color: Colors.grey)),
              );
            }

            return Column(
              children: snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _buildReportCard(data, collectionName);
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildCategorySectionOthers(String collectionName, String currentUserId) {
    String displayName = "";
    switch (collectionName) {
      case "missing_items":
        displayName = "Missing Items";
        break;
      case "missingPersons":
        displayName = "Missing Persons";
        break;
      case "receivedItems":
        displayName = "Received Items";
        break;
      case "personSightings":
        displayName = "Person Sightings";
        break;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          displayName,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrange),
        ),
        const SizedBox(height: 6),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection(collectionName)
              .where('userId', isNotEqualTo: currentUserId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text("No reports from others.", style: TextStyle(fontSize: 14, color: Colors.grey)),
              );
            }

            return Column(
              children: snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return _buildReportCard(data, collectionName);
              }).toList(),
            );
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final currentUserId = user?.uid ?? '';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Reports"),
          backgroundColor: Colors.teal,
          bottom: const TabBar(
            tabs: [
              Tab(text: "By Me"),
              Tab(text: "By Others"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategorySection("missing_items", currentUserId),
                  _buildCategorySection("missingPersons", currentUserId),
                  _buildCategorySection("receivedItems", currentUserId),
                  _buildCategorySection("personSightings", currentUserId),
                ],
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategorySectionOthers("missing_items", currentUserId),
                  _buildCategorySectionOthers("missingPersons", currentUserId),
                  _buildCategorySectionOthers("receivedItems", currentUserId),
                  _buildCategorySectionOthers("personSightings", currentUserId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
