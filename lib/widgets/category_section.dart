import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'report_card.dart';

class CategorySection extends StatelessWidget {
  final String collectionName;
  final String currentUserId;
  final bool byOthers;
  final Function(Map<String, dynamic> data, String collectionName)? onFound;
  final Function(Map<String, dynamic> data, String collectionName)? onReportTap;

  const CategorySection({
    super.key,
    required this.collectionName,
    required this.currentUserId,
    this.byOthers = false,
    this.onFound,
    this.onReportTap,
  });

  String _getCollectionDisplayName() {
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

  @override
  Widget build(BuildContext context) {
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
          return const Center(
            child: CircularProgressIndicator(color: Colors.teal),
          );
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _getCollectionDisplayName(),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),
            ...snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              data['id'] = doc.id;
              return ReportCard(
                data: data,
                collectionName: collectionName,
                isOther: byOthers,
                onTap: () {
                  if (onReportTap != null) {
                    onReportTap!(data, collectionName);
                  }
                },
                onFound: !byOthers
                    ? () {
                        if (onFound != null) {
                          onFound!(data, collectionName);
                        }
                      }
                    : null,
              );
            }).toList(),
          ],
        );
      },
    );
  }
}
