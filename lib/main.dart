import 'package:campus_connect/Auth/Auth_gate.dart';
import 'package:campus_connect/welcome_page.dart';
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

final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

class CampusConnectApp extends StatelessWidget {
  const CampusConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, currentMode, __) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Campus Connect',
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color.fromARGB(255, 19, 103, 129),
              brightness: Brightness.light,
            ),
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color.fromARGB(255, 19, 103, 129),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color.fromARGB(255, 19, 103, 129),
              brightness: Brightness.dark,
            ),
            textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color.fromARGB(255, 19, 103, 129),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
          ),
          //AuthGate handles routing: Login -> Profile Setup -> Role Home
          //home: const AuthGate(),
          home: const WelcomePage()
        );
      },
    );
  }
}

