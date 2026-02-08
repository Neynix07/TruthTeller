import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Import this
import 'firebase_options.dart'; // This file is created by 'flutterfire configure'
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  // If you haven't run 'flutterfire configure', this line will fail.
  // For a quick fix without CLI, use the manual options (ask me if needed).
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TruthStream',
      theme: ThemeData.dark(),
      home: HomeScreen(),
    );
  }
}