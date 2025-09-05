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
  final _descController = TextEditingController();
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
    if (picked != null) setState(() => _lastSeenDate = picked);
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    if (_nameController.text.isEmpty ||
        _descController.text.isEmpty ||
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
      "description": _descController.text.trim(),
      "age": _ageController.text.trim(),
      "gender": _gender,
      "lastSeenDate": DateFormat('yyyy-MM-dd').format(_lastSeenDate!),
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
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  InputDecoration _buildInputDecoration(String label) {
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
        title: const Text("Add Missing Person"),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: _buildInputDecoration("Full Name"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: _buildInputDecoration("Description"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              decoration: _buildInputDecoration("Age"),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: _buildInputDecoration("Gender"),
              items: ["Male", "Female", "Other"]
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (val) => setState(() => _gender = val),
            ),
            const SizedBox(height: 15),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _buildInputDecoration("Last Seen Date"),
                child: Text(
                  _lastSeenDate == null
                      ? "Select Date"
                      : DateFormat.yMMMd().format(_lastSeenDate!),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _lastSeenLocationController,
              decoration: _buildInputDecoration("Last Seen Location"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _contactNameController,
              decoration: _buildInputDecoration("Contact Person Name"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _contactPhoneController,
              keyboardType: TextInputType.phone,
              decoration: _buildInputDecoration("Contact Phone"),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo),
                  label: const Text("Upload Photo", style: TextStyle(fontSize: 16,color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                  ),
                ),
                const SizedBox(width: 15),
                _pickedImage != null
                    ? CircleAvatar(
                        radius: 30,
                        backgroundImage: FileImage(_pickedImage!),
                      )
                    : const Text("No photo selected"),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
              ),
               child: const Text(
                "Submit",
                style: TextStyle(fontSize: 16,color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
