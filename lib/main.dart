import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:device_preview/device_preview.dart';
import 'package:missing_found_app/screens/initial_screen.dart';
import 'firebase_options.dart';
import 'screens/main_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    DevicePreview(
      enabled: true, // Set to false to disable
      builder: (context) => const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      useInheritedMediaQuery: true, // Needed for DevicePreview
      locale: DevicePreview.locale(context), // Adapts locale
      builder: DevicePreview.appBuilder, // Wraps app for preview
      debugShowCheckedModeBanner: false,
      title: 'Missing & Found',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: FirebaseAuth.instance.currentUser == null
          ? const WelcomeScreen()
          : const MainScreen(),
    );
  }
}
