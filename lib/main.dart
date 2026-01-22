import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://lbyljkbmgxtenulrlbuz.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxieWxqa2JtZ3h0ZW51bHJsYnV6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjgwNTQ2MDYsImV4cCI6MjA4MzYzMDYwNn0.iIpCOBegLYLKqkdTVgIcowZzKQoiYkBjrrFkidh4QXc',
  );

  final supabase = Supabase.instance.client;
  try {
    await supabase.auth.signUp(email: 'test@example.com', password: 'password123');
  } catch (e) {
    debugPrint('Sign-up skipped: $e');
  }
  try {
    await supabase.auth.signInWithPassword(email: 'test@example.com', password: 'password123');
    debugPrint('Signed in successfully!');
  } catch (e) {
    debugPrint('Sign-in error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photo Vault',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const AuthScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}