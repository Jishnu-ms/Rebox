import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddMissingPersonScreen extends StatefulWidget {
  const AddMissingPersonScreen({super.key});

  @override
  State<AddMissingPersonScreen> createState() => _AddMissingPersonScreenState();
}

class _AddMissingPersonScreenState extends State<AddMissingPersonScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController(); // <-- Description controller
  final _ageController = TextEditingController();
  final _lastSeenLocationController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();

  String? _gender;
  DateTime? _lastSeenDate;
  File? _pickedImage;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _lastSeenDate = picked;
      });
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _pickedImage = File(image.path);
      });
    }
  }

  Future<void> _submit() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    if (_nameController.text.isEmpty ||
        _descController.text.isEmpty || // <-- Check description
        _ageController.text.isEmpty ||
        _gender == null ||
        _lastSeenDate == null ||
        _lastSeenLocationController.text.isEmpty ||
        _contactNameController.text.isEmpty ||
        _contactPhoneController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    final missingPersonData = {
      "name": _nameController.text.trim(),
      "description": _descController.text.trim(), // <-- Add description
      "age": _ageController.text.trim(),
      "gender": _gender,
      "lastSeenDate": _lastSeenDate != null
          ? DateFormat('yyyy-MM-dd').format(_lastSeenDate!)
          : null,
      "location": _lastSeenLocationController.text.trim(),
      "contactName": _contactNameController.text.trim(),
      "contactPhone": _contactPhoneController.text.trim(),
      "photo": _pickedImage?.path,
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
          .collection("missingPersons")
          .add(missingPersonData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Missing person added successfully!")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Missing Person")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Full Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Description
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
              maxLines: 3, // Multi-line input
            ),
            const SizedBox(height: 15),

            // Age
            TextField(
              controller: _ageController,
              decoration: const InputDecoration(
                labelText: "Age",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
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

            // Date picker
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: "Last Seen Date",
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _lastSeenDate == null
                      ? "Select Date"
                      : DateFormat.yMMMd().format(_lastSeenDate!),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Last seen location
            TextField(
              controller: _lastSeenLocationController,
              decoration: const InputDecoration(
                labelText: "Last Seen Location",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Contact person name
            TextField(
              controller: _contactNameController,
              decoration: const InputDecoration(
                labelText: "Contact Person Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Contact phone
            TextField(
              controller: _contactPhoneController,
              decoration: const InputDecoration(
                labelText: "Contact Phone",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),

            // Photo Upload
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo),
                  label: const Text("Upload Photo"),
                ),
                const SizedBox(width: 10),
                _pickedImage != null
                    ? CircleAvatar(
                        radius: 30,
                        backgroundImage: FileImage(_pickedImage!),
                      )
                    : const Text("No photo selected"),
              ],
            ),
            const SizedBox(height: 30),

            // Submit button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.teal,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _submit,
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
