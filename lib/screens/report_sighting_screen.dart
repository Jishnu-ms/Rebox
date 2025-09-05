import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ReportSightingScreen extends StatefulWidget {
  const ReportSightingScreen({super.key});

  @override
  State<ReportSightingScreen> createState() => _ReportSightingScreenState();
}

class _ReportSightingScreenState extends State<ReportSightingScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _relationController = TextEditingController();

  String? _gender;
  DateTime? _sightingDate;

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _sightingDate = picked);
    }
  }

  Future<void> _submit() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("User not logged in")));
      return;
    }

    if (_nameController.text.isEmpty ||
        _ageController.text.isEmpty ||
        _gender == null ||
        _locationController.text.isEmpty ||
        _sightingDate == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Please fill all required fields")));
      return;
    }

    final sightingData = {
      "name": _nameController.text.trim(),
      "age": _ageController.text.trim(),
      "category": _gender,
      "location": _locationController.text.trim(),
      "date": DateFormat('yyyy-MM-dd').format(_sightingDate!),
      "description": _notesController.text.trim(),
      "contact": _contactController.text.trim(),
      "relation": _relationController.text.trim(),
      "addedBy": {
        "uid": user.uid,
        "email": user.email,
        "displayName": user.displayName,
      },
      "timestamp": FieldValue.serverTimestamp(),
      "userId": user.uid,
    };

    try {
      await FirebaseFirestore.instance
          .collection("personSightings")
          .add(sightingData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sighting reported successfully!")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    _contactController.dispose();
    _relationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Person Sighting")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Person's Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Gender dropdown
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: const InputDecoration(
                labelText: "Gender",
                border: OutlineInputBorder(),
              ),
              items: ["Male", "Female", "Other"]
                  .map((gender) => DropdownMenuItem(
                        value: gender,
                        child: Text(gender),
                      ))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _gender = val;
                });
              },
            ),
            const SizedBox(height: 15),

            // Age
            TextField(
              controller: _ageController,
              decoration: const InputDecoration(
                labelText: "Age / Approximate Age",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 15),

            // Location
            TextField(
              controller: _locationController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: "Location Seen",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Contact (optional)
            TextField(
              controller: _contactController,
              decoration: const InputDecoration(
                labelText: "Contact Number (optional)",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 15),

            // Relation (optional)
            TextField(
              controller: _relationController,
              decoration: const InputDecoration(
                labelText: "Relation (optional)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Date Picker
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: "Date of Sighting",
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _sightingDate == null
                      ? "Select Date"
                      : DateFormat.yMMMd().format(_sightingDate!),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Notes
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Additional Notes",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 30),

            // Submit Button
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "Submit",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
