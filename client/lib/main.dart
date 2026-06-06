import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes — Flutter ⇄ Rust gRPC',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F3460),
        useMaterial3: true,
        brightness: Brightness.light,
      ),
      home: const HomeScreen(),
    );
  }
}
