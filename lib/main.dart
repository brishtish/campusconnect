import 'package:campus_connect/Auth/Auth_gate.dart';
import 'package:campus_connect/Teacher/teacher_home_feed.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// main.dart — App entry point
// Initializes Supabase and launches the app.
// AuthGate is the home widget and handles all routing logic.

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vyzbntdpjxvscsofcghg.supabase.co',
    anonKey: 'sb_publishable_w2hEqt2YbtytO7hZuPzIGA_SpIxUrn9',
  );

  runApp(const CampusConnectApp());
}

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Connect',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 19, 103, 129),
          brightness: Brightness.light,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color.fromARGB(255, 19, 103, 129),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
       //AuthGate handles routing: Login -> Profile Setup -> Role Home
      home: const AuthGate(),
      routes: {
        '/': (context) => const AuthGate()
      },
      //home: const TeacherHomeFeed()
    );
  }
}
