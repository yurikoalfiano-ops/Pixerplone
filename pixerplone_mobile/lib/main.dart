import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ilpjhjctmhcamkuomsyp.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlscGpoamN0bWhjYW1rdW9tc3lwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODgxMzQxNTUsImV4cCI6MjEwMzcxMDE1NX0.EOgSiTQEvZWTASx09Oqc2U4XOzSb_ErYd0Ahd4fqJYU',
  );

  runApp(const PixerploneApp());
}

final supabase = Supabase.instance.client;

class PixerploneApp extends StatelessWidget {
  const PixerploneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pixerplone — Piket Kelas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(),
        colorSchemeSeed: const Color(0xFF3B82F6),
      ),
      home: const LoginPage(),
    );
  }
}
