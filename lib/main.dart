import 'package:flutter/material.dart';
import 'package:next_note/auth.dart';
import 'package:next_note/notes.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  await Supabase.initialize(
      url: "https://aydfwdjocyiqoybstjuc.supabase.co",
      anonKey: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImF5ZGZ3ZGpvY3lpcW95YnN0anVjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkzNDA5MTMsImV4cCI6MjA3NDkxNjkxM30.wNGl-tZaGoF9CXdpNtbXNvYWvcWfI01b0He_GXbeSPA"
  );
  runApp(const MyApp());
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: supabase.auth.currentUser == null ? AuthPage() : NotesPage(),
    );
  }
}
