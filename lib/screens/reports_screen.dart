// File: reports_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class ReportsScreen extends StatefulWidget {
  final int initialTab;
  const ReportsScreen({super.key, this.initialTab = 0});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late int _selectedIndex;
  final List<String> _sections = ["By Me", "By Others", "Resolved", "Home", "Profile"];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTab;
  }

  void _onNavTap(int index) {
    final user = FirebaseAuth.instance.currentUser;
    setState(() => _selectedIndex = index);

    if (index == 3) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
      );
    } else if (index == 4) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ProfileScreen(user: user)),
      );
    }
  }

  String _getCollectionDisplayName(String collectionName) {
    switch (collectionName) {
      case "missing_items":
        return "Missing Items";
      case "missingPersons":
        return "Missing Persons";
      case "receivedItems":
        return "Received Items";
      case "personSightings":
        return "Person Sightings";
      default:
        return "Reports";
    }
  }

  Widget _buildCategorySectionWithHeader(String collectionName, String currentUserId,
      {bool byOthers = false}) {
    final displayName = _getCollectionDisplayName(collectionName);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            displayName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
        ),
        _buildCategorySection(collectionName, currentUserId, byOthers: byOthers),
      ],
    );
  }

  Widget _buildCategorySection(String collectionName, String currentUserId,
      {bool byOthers = false}) {
    return StreamBuilder<QuerySnapshot>(
      stream: byOthers
          ? FirebaseFirestore.instance
              .collection(collectionName)
              .where('userId', isNotEqualTo: currentUserId)
              .snapshots()
          : FirebaseFirestore.instance
              .collection(collectionName)
              .where('userId', isEqualTo: currentUserId)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.teal));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              byOthers ? "No reports from others." : "No reports submitted.",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          );
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            data['id'] = doc.id;
            return _buildReportCard(context, data, collectionName, byOthers,
                showFoundButton: !byOthers);
          }).toList(),
        );
      },
    );
  }

  Widget _buildResolvedReports() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('resolvedReports')
          .orderBy('resolvedAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text("No resolved reports.", style: TextStyle(fontSize: 14, color: Colors.grey)),
          );
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            data['id'] = doc.id;
            return _buildReportCard(context, data, data['originalCollection'], true, showFoundButton: false);
          }).toList(),
        );
      },
    );
  }

  Widget _buildReportCard(
      BuildContext context, Map<String, dynamic> data, String collectionName, bool isOther,
      {bool showFoundButton = false}) {
    String title = '';
    String date = '';
    String category = data['category'] ?? '-';
    String description = data['description'] ?? '-';
    String location = data['location'] ?? '-';
    String photo = data['photo'] ?? '';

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

    final addedBy = data['addedBy'] as Map<String, dynamic>? ?? {};
    final reporterName = addedBy['displayName'] ?? '';
    final reporterEmail = addedBy['email'] ?? '';

    String resolvedAtText = '';
    if (data.containsKey('resolvedAt') && data['resolvedAt'] is Timestamp) {
      resolvedAtText =
          DateFormat.yMMMd().add_jm().format((data['resolvedAt'] as Timestamp).toDate());
    }

    return GestureDetector(
      onTap: () => _showReportDetails(context, data, collectionName),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.teal.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.report, color: Colors.teal, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (showFoundButton)
                  ElevatedButton.icon(
                    onPressed: () => _markAsFound(context, collectionName, data['id'], data),
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text("Found", style: TextStyle(fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.category, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text(category, style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 16),
                const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text(date, style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.location_on, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(child: Text(location, style: const TextStyle(fontSize: 14))),
              ],
            ),
            if (isOther)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(Icons.person, size: 18, color: Colors.grey),
                    const SizedBox(width: 6),
                    Expanded(
                        child: Text("Reported by: $reporterName", style: const TextStyle(fontSize: 14))),
                  ],
                ),
              ),
            if (photo.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    photo,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Text("Image not available"),
                  ),
                ),
              ),
            if (resolvedAtText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text("Resolved At: $resolvedAtText",
                    style: const TextStyle(fontSize: 12, color: Colors.green)),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text("Description: $description", style: const TextStyle(fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  void _markAsFound(BuildContext context, String collectionName, String docId, Map<String, dynamic> data) async {
    try {
      await FirebaseFirestore.instance.collection('resolvedReports').add({
        ...data,
        'originalCollection': collectionName,
        'resolvedAt': FieldValue.serverTimestamp(),
      });
      await FirebaseFirestore.instance.collection(collectionName).doc(docId).delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Report marked as resolved.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error resolving report: $e")),
      );
    }
  }

  void _showReportDetails(BuildContext context, Map<String, dynamic> data, String collectionName) {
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
                    child: Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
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
                  const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Text(date, style: const TextStyle(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on, size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(child: Text(location, style: const TextStyle(fontSize: 16))),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.person, size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(child: Text("Reporter: $reporterName", style: const TextStyle(fontSize: 16))),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.mail, size: 20, color: Colors.grey),
                  const SizedBox(width: 6),
                  Expanded(child: Text("Contact: $reporterEmail", style: const TextStyle(fontSize: 16))),
                ],
              ),
              const SizedBox(height: 12),
              Text("Description:", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
                      errorBuilder: (_, __, ___) => const Text("Image not available"),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_sections[_selectedIndex]),
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _selectedIndex == 0
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCategorySectionWithHeader("missing_items", currentUserId),
                  _buildCategorySectionWithHeader("missingPersons", currentUserId),
                  _buildCategorySectionWithHeader("receivedItems", currentUserId),
                  _buildCategorySectionWithHeader("personSightings", currentUserId),
                ],
              )
            : _selectedIndex == 1
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCategorySectionWithHeader("missing_items", currentUserId, byOthers: true),
                      _buildCategorySectionWithHeader("missingPersons", currentUserId, byOthers: true),
                      _buildCategorySectionWithHeader("receivedItems", currentUserId, byOthers: true),
                      _buildCategorySectionWithHeader("personSightings", currentUserId, byOthers: true),
                    ],
                  )
                : _buildResolvedReports(),
      ),
    );
  }
}
