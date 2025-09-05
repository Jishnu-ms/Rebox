// File: reports_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/category_section.dart';
import '../widgets/resolved_report_card.dart';

class ReportsScreen extends StatefulWidget {
  final int initialTab;
  const ReportsScreen({super.key, this.initialTab = 0});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late int _selectedIndex;
  final List<String> _sections = ["By Me", "By Others", "Resolved"];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTab;
  }

  void _markAsFound(Map<String, dynamic> data, String collectionName) async {
    try {
      await FirebaseFirestore.instance.collection('resolvedReports').add({
        ...data,
        'originalCollection': collectionName,
        'resolvedAt': FieldValue.serverTimestamp(),
      });
      await FirebaseFirestore.instance
          .collection(collectionName)
          .doc(data['id'])
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Report marked as resolved.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error resolving report: $e")),
      );
    }
  }

  void _showReportDetails(Map<String, dynamic> data, String collectionName) {
    String title = '';
    String date = '';
    String category = data['category'] ?? '-';
    String description = data['description'] ?? '-';
    String location = data['location'] ?? '-';
    String photo = data['photo'] ?? '';

    final addedBy = data['addedBy'] as Map<String, dynamic>? ?? {};
    final reporterName = addedBy['displayName'] ?? 'Unknown';
    final reporterEmail = addedBy['email'] ?? 'Unknown';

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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.report, color: Colors.teal, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.category, size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(category, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 16),
                  const Icon(Icons.calendar_today,
                      size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(date, style: const TextStyle(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text(location,
                          style: const TextStyle(fontSize: 16))),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.person, size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text("Reporter: $reporterName",
                          style: const TextStyle(fontSize: 16))),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.mail, size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text("Contact: $reporterEmail",
                          style: const TextStyle(fontSize: 16))),
                ],
              ),
              const SizedBox(height: 12),
              const Text("Description:",
                  style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(description, style: const TextStyle(fontSize: 16)),
              if (photo.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      photo,
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Text("Image not available"),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final currentUserId = user?.uid ?? '';

    Widget content;
    if (_selectedIndex == 0) {
      // By Me
      content = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CategorySection(
              collectionName: "missing_items",
              currentUserId: currentUserId,
              onReportTap: _showReportDetails,
              onFound: _markAsFound,
            ),
            CategorySection(
              collectionName: "missingPersons",
              currentUserId: currentUserId,
              onReportTap: _showReportDetails,
              onFound: _markAsFound,
            ),
            CategorySection(
              collectionName: "receivedItems",
              currentUserId: currentUserId,
              onReportTap: _showReportDetails,
              onFound: _markAsFound,
            ),
            CategorySection(
              collectionName: "personSightings",
              currentUserId: currentUserId,
              onReportTap: _showReportDetails,
              onFound: _markAsFound,
            ),
          ],
        ),
      );
    } else if (_selectedIndex == 1) {
      // By Others
      content = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CategorySection(
              collectionName: "missing_items",
              currentUserId: currentUserId,
              byOthers: true,
              onReportTap: _showReportDetails,
              onFound: _markAsFound,
            ),
            CategorySection(
              collectionName: "missingPersons",
              currentUserId: currentUserId,
              byOthers: true,
              onReportTap: _showReportDetails,
              onFound: _markAsFound,
            ),
            CategorySection(
              collectionName: "receivedItems",
              currentUserId: currentUserId,
              byOthers: true,
              onReportTap: _showReportDetails,
              onFound: _markAsFound,
            ),
            CategorySection(
              collectionName: "personSightings",
              currentUserId: currentUserId,
              byOthers: true,
              onReportTap: _showReportDetails,
              onFound: _markAsFound,
            ),
          ],
        ),
      );
    } else {
      // Resolved reports
      content = SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('resolvedReports')
              .orderBy('resolvedAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text("No resolved reports.",
                    style: TextStyle(fontSize: 14, color: Colors.grey)),
              );
            }

            return Column(
              children: snapshot.data!.docs.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                data['id'] = doc.id;
                return ResolvedReportCard(
                  data: data,
                  collectionName: data['originalCollection'],
                  onTap: () =>
                      _showReportDetails(data, data['originalCollection']),
                );
              }).toList(),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_sections[_selectedIndex]),
        backgroundColor: Colors.teal,
      ),
      body: content,
    );
  }
}
