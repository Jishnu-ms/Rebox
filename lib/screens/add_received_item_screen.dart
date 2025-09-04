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
  final _locationController = TextEditingController();

  String? _category;
  DateTime? _dateFound;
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
        _dateFound = picked;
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

    if (_itemNameController.text.isEmpty ||
        _category == null ||
        _locationController.text.isEmpty ||
        _dateFound == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    final receivedItemData = {
      "itemName": _itemNameController.text.trim(),
      "category": _category,
      "locationFound": _locationController.text.trim(),
      "dateFound":
          _dateFound != null ? DateFormat('yyyy-MM-dd').format(_dateFound!) : null,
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Received Item")),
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

            // Category Dropdown
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(),
              ),
              items: ["Electronics", "Jewelry", "Documents", "Other"]
                  .map((cat) => DropdownMenuItem(
                        value: cat,
                        child: Text(cat),
                      ))
                  .toList(),
              onChanged: (val) {
                setState(() {
                  _category = val;
                });
              },
            ),
            const SizedBox(height: 15),

            // Location
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: "Location Found",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),

            // Date Picker
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: "Date Found",
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _dateFound == null
                      ? "Select Date"
                      : DateFormat.yMMMd().format(_dateFound!),
                ),
              ),
            ),
            const SizedBox(height: 15),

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

            // Submit Button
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
