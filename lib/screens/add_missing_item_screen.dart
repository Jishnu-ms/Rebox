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
    if (picked != null) setState(() => _selectedDate = picked);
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
        _selectedCategory == null ||
        _selectedDate == null ||
        _locationController.text.isEmpty ||
        _ownerNameController.text.isEmpty ||
        _contactPhoneController.text.isEmpty ||
        _condition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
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
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Add Missing Item"),
        backgroundColor: Colors.teal,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _itemNameController,
              decoration: _buildInputDecoration("Item Name"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _descController,
              maxLines: 3,
              decoration: _buildInputDecoration("Description"),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: _buildInputDecoration("Category"),
              items: _categories
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
            const SizedBox(height: 15),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _buildInputDecoration("Date Lost"),
                child: Text(
                  _selectedDate == null
                      ? "Select Date"
                      : DateFormat.yMMMd().format(_selectedDate!),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _locationController,
              decoration: _buildInputDecoration("Location Lost"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _ownerNameController,
              decoration: _buildInputDecoration("Owner Name"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _contactPhoneController,
              keyboardType: TextInputType.phone,
              decoration: _buildInputDecoration("Contact Phone"),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _serialController,
              decoration: _buildInputDecoration("Serial/ID Number (optional)"),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _condition,
              decoration: _buildInputDecoration("Condition"),
              items: _conditions
                  .map((cond) => DropdownMenuItem(value: cond, child: Text(cond)))
                  .toList(),
              onChanged: (val) => setState(() => _condition = val),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.photo),
                  label: const Text("Upload Photo",style: TextStyle(fontSize: 16,color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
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
