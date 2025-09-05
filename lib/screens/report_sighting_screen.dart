import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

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
 final ImagePicker _picker = ImagePicker();
  String? _gender;
  DateTime? _sightingDate;

    File? _pickedImage;

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _sightingDate = picked);
  }

    Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) setState(() => _pickedImage = File(image.path));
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
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fill all required fields")));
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

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Report Person Sighting"),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(controller: _nameController, decoration: _inputDecoration("Person's Name")),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: _inputDecoration("Gender"),
              items: ["Male", "Female", "Other"]
                  .map((gender) => DropdownMenuItem(value: gender, child: Text(gender)))
                  .toList(),
              onChanged: (val) => setState(() => _gender = val),
            ),
            const SizedBox(height: 15),
            TextField(controller: _ageController, decoration: _inputDecoration("Age / Approximate Age"), keyboardType: TextInputType.number),
            const SizedBox(height: 15),
            TextField(controller: _locationController, decoration: _inputDecoration("Location Seen"), maxLines: 2),
            const SizedBox(height: 15),
            TextField(controller: _contactController, decoration: _inputDecoration("Contact Number (optional)"), keyboardType: TextInputType.phone),
            const SizedBox(height: 15),
            TextField(controller: _relationController, decoration: _inputDecoration("Relation (optional)")),
            const SizedBox(height: 15),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _inputDecoration("Date of Sighting"),
                child: Text(_sightingDate == null ? "Select Date" : DateFormat.yMMMd().format(_sightingDate!)),
              ),
            ),
            const SizedBox(height: 15),
            TextField(controller: _notesController, decoration: _inputDecoration("Additional Notes"), maxLines: 3),
            
                const SizedBox(width: 15),
                const SizedBox(height: 15),
                  Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo),
                  label: const Text("Upload Photo", style: TextStyle(fontSize: 16,color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                  ),
                ),
                const SizedBox(width: 15),
                _pickedImage != null
                    ? CircleAvatar(radius: 30, backgroundImage: FileImage(_pickedImage!))
                    : const Text("No photo selected"),
              ],
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),


              child: const Text("Submit",  style: TextStyle(fontSize: 16,color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
