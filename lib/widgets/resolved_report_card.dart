// File: widgets/resolved_report_card.dart
import 'package:flutter/material.dart';

class ResolvedReportCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String collectionName;
  final VoidCallback onTap;

  const ResolvedReportCard({
    super.key,
    required this.data,
    required this.collectionName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = data['itemName'] ?? data['name'] ?? "Unnamed";
    final description = data['description'] ?? "No description";
    final category = data['category'] ?? "-";
    final location = data['location'] ?? "-";
    final date = data['dateLost'] ??
        data['lastSeenDate'] ??
        data['dateFound'] ??
        data['date'] ??
        "-";

    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 6, // Shadow depth
        shadowColor: Colors.teal.withOpacity(0.4), // Teal tinted shadow
        child: Container(
          height: 130,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
           
              color: Colors.white,
             
            
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Small colored box instead of image
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.teal.shade100,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                   
                  ],
                ),
                child: const Icon(Icons.check, color: Colors.teal, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 17,
                            color: Colors.black87)),
                    const SizedBox(height: 4),
                    Text(description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            fontStyle: FontStyle.italic)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.category,
                            size: 15, color: Colors.teal),
                        const SizedBox(width: 4),
                        Text(category,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade800)),
                        const SizedBox(width: 12),
                        const Icon(Icons.calendar_today,
                            size: 15, color: Colors.teal),
                        const SizedBox(width: 4),
                        Text(date,
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade800)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 15, color: Colors.teal),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade800)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.check_circle, color: Colors.teal, size: 26),
            ],
          ),
        ),
      ),
    );
  }
}
