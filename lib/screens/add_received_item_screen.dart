import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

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

  void _submit() {
    // TODO: integrate Firebase later
    Navigator.pop(context);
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
