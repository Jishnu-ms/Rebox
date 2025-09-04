import 'package:flutter/material.dart';
import 'screens/registration_screen.dart';

void main() {
  runApp(const MissingFoundApp());
}

class MissingFoundApp extends StatelessWidget {
  const MissingFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Missing & Found',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const RegistrationScreen(), // Directly load RegistrationScreen
    );
  }
}
