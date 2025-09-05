import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddMissingItemScreen extends StatefulWidget {
  const AddMissingItemScreen({super.key});

  @override
  State<AddMissingItemScreen> createState() => _AddMissingItemScreenState();
}

class _AddMissingItemScreenState extends State<AddMissingItemScreen> {
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _contactPhoneController = TextEditingController();
  final TextEditingController _serialController = TextEditingController();

  String? _selectedCategory;
  String? _condition;
  DateTime? _selectedDate;
  File? _pickedImage;

  final List<String> _categories = [
    "Electronics",
    "Jewelry",
    "Documents",
    "Clothing",
    "Other"
  ];

  final List<String> _conditions = ["New", "Used", "Damaged"];

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() => _pickedImage = File(image.path));
    }
  }

  Future<void> _submit() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("User not logged in")));
      return;
    }

    if (_itemNameController.text.isEmpty ||
        _descController.text.isEmpty ||
        _selectedCategory == null ||
        _selectedDate == null ||
        _locationController.text.isEmpty ||
        _ownerNameController.text.isEmpty ||
        _contactPhoneController.text.isEmpty ||
        _condition == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    final missingItemData = {
      "itemName": _itemNameController.text.trim(),
      "description": _descController.text.trim(),
      "category": _selectedCategory,
      "dateLost": DateFormat('yyyy-MM-dd').format(_selectedDate!),
      "location": _locationController.text.trim(),
      "ownerName": _ownerNameController.text.trim(),
      "contactPhone": _contactPhoneController.text.trim(),
      "serialNumber": _serialController.text.trim(),
      "condition": _condition,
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
          .collection("missing_items")
          .add(missingItemData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Missing item added successfully!")),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  void dispose() {
    _itemNameController.dispose();
    _descController.dispose();
    _locationController.dispose();
    _ownerNameController.dispose();
    _contactPhoneController.dispose();
    _serialController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Missing Item")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Item Name
            TextField(
              controller: _itemNameController,
              decoration: const InputDecoration(
                labelText: "Item Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Description
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Description",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Category dropdown
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(),
              ),
              items: _categories
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      ))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _selectedCategory = val;
                });
              },
            ),
            const SizedBox(height: 15),

            // Date picker
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: "Date Lost",
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _selectedDate == null
                      ? "Select Date"
                      : DateFormat.yMMMd().format(_selectedDate!),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Location
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: "Location Lost",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Owner Name
            TextField(
              controller: _ownerNameController,
              decoration: const InputDecoration(
                labelText: "Owner Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Contact Phone
            TextField(
              controller: _contactPhoneController,
              decoration: const InputDecoration(
                labelText: "Contact Phone",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 15),

            // Serial/ID Number
            TextField(
              controller: _serialController,
              decoration: const InputDecoration(
                labelText: "Serial/ID Number (optional)",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Condition Dropdown
            DropdownButtonFormField<String>(
              value: _condition,
              decoration: const InputDecoration(
                labelText: "Condition",
                border: OutlineInputBorder(),
              ),
              items: _conditions
                  .map((cond) => DropdownMenuItem(
                        value: cond,
                        child: Text(cond),
                      ))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _condition = val;
                });
              },
            ),
            const SizedBox(height: 15),

            // Photo upload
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
