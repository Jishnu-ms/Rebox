import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddReceivedItemScreen extends StatefulWidget {
  const AddReceivedItemScreen({super.key});

  @override
  State<AddReceivedItemScreen> createState() => _AddReceivedItemScreenState();
}

class _AddReceivedItemScreenState extends State<AddReceivedItemScreen> {
  final _itemNameController = TextEditingController();
  final _descController = TextEditingController();
  final _locationController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _serialController = TextEditingController();

  String? _category;
  String? _condition;
  DateTime? _dateFound;
  File? _pickedImage;

  final List<String> _categories = ["Electronics", "Jewelry", "Documents", "Other"];
  final List<String> _conditions = ["New", "Used", "Damaged"];

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _dateFound = picked);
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

    if (_itemNameController.text.isEmpty ||
        _descController.text.isEmpty ||
        _category == null ||
        _locationController.text.isEmpty ||
        _ownerNameController.text.isEmpty ||
        _contactPhoneController.text.isEmpty ||
        _condition == null ||
        _dateFound == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    final receivedItemData = {
      "itemName": _itemNameController.text.trim(),
      "description": _descController.text.trim(),
      "category": _category,
      "location": _locationController.text.trim(),
      "ownerName": _ownerNameController.text.trim(),
      "contactPhone": _contactPhoneController.text.trim(),
      "serialNumber": _serialController.text.trim(),
      "condition": _condition,
      "dateFound": DateFormat('yyyy-MM-dd').format(_dateFound!),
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
          .collection("receivedItems")
          .add(receivedItemData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Received item added successfully!")),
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
        title: const Text("Add Received Item"),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(controller: _itemNameController, decoration: _inputDecoration("Item Name")),
            const SizedBox(height: 15),
            TextField(controller: _descController, maxLines: 3, decoration: _inputDecoration("Description")),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: _inputDecoration("Category"),
              items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _category = val),
            ),
            const SizedBox(height: 15),
            TextField(controller: _locationController, decoration: _inputDecoration("Location Found")),
            const SizedBox(height: 15),
            TextField(controller: _ownerNameController, decoration: _inputDecoration("Found By (Owner Name)")),
            const SizedBox(height: 15),
            TextField(controller: _contactPhoneController, decoration: _inputDecoration("Contact Phone"), keyboardType: TextInputType.phone),
            const SizedBox(height: 15),
            TextField(controller: _serialController, decoration: _inputDecoration("Serial/ID Number (optional)")),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _condition,
              decoration: _inputDecoration("Condition"),
              items: _conditions.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (val) => setState(() => _condition = val),
            ),
            const SizedBox(height: 15),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _inputDecoration("Date Found"),
                child: Text(_dateFound == null ? "Select Date" : DateFormat.yMMMd().format(_dateFound!)),
              ),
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
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 4,
              ),
              child: const Text("Submit", style: TextStyle(fontSize: 16,color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
