import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart'; // ✅ For clipboard fallback

class ReportCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String collectionName;
  final bool isOther;
  final VoidCallback? onTap;
  final VoidCallback? onFound;

  const ReportCard({
    super.key,
    required this.data,
    required this.collectionName,
    this.isOther = false,
    this.onTap,
    this.onFound,
  });

  Future<void> _shareReport(BuildContext context, String message) async {
    try {
      await Share.share(message, subject: "Report");
      await Clipboard.setData(ClipboardData(text: message));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Report copied to clipboard")),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error while sharing: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    String title = '';
    String date = '';
    String category = data['category'] ?? '-';
    String description = data['description'] ?? '-';
    String location = data['location'] ?? '-';

    // Extra fields for resolved reports
    String resolvedDate = '';
    String resolvedDescription = data['resolvedDescription'] ?? '';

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
      case 'resolvedReports':
        title = data['title'] ?? 'Resolved Report';
        description = data['description'] ?? '-';

        if (data['resolvedAt'] is Timestamp) {
          final DateTime dt = (data['resolvedAt'] as Timestamp).toDate();
          resolvedDate =
              "${dt.day}-${dt.month}-${dt.year} at ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
        } else {
          resolvedDate = "-";
        }
        break;
    }

    /// Prepare share message
    String shareMessage = """
📢 Report: $title

📖 Description: $description
📂 Category: $category
📍 Location: $location
📅 Date: $date
${collectionName == 'resolvedReports' ? "✅ Resolved on: $resolvedDate\nNotes: $resolvedDescription" : ""}
""";

    return GestureDetector(
      onTap: onTap,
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
            /// Header Row
            Row(
              children: [
                const Icon(Icons.report, color: Colors.teal, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),

                /// ✅ Show Share button ONLY if not resolvedReports
                if (collectionName != 'resolvedReports')
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.teal),
                    onPressed: () => _shareReport(context, shareMessage),
                  ),

                /// ✅ Show Found button ONLY if not other & not resolvedReports
                if (!isOther &&
                    onFound != null &&
                    collectionName != 'resolvedReports')
                  ElevatedButton.icon(
                    onPressed: onFound,
                    icon: const Icon(Icons.check, size: 16),
                    label: const Text("Found", style: TextStyle(fontSize: 14)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            /// Category + Date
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

            /// Location
            Row(
              children: [
                const Icon(Icons.location_on, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    location,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),

            /// Resolved info
            if (collectionName == 'resolvedReports') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    "Resolved on $resolvedDate",
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              if (resolvedDescription.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  "Notes: $resolvedDescription",
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                ),
              ]
            ]
          ],
        ),
      ),
    );
  }
}
