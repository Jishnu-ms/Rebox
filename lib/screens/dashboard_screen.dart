import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  final foundCases = const [
    {"name": "John Doe", "status": "Found"},
    {"name": "Jane Smith", "status": "Found"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Later: implement sharing with police
            },
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: foundCases.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(foundCases[index]["name"]!),
              subtitle: Text("Status: ${foundCases[index]["status"]}"),
              trailing: const Icon(Icons.verified, color: Colors.green),
            ),
          );
        },
      ),
    );
  }
}
