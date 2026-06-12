import 'package:campus_connect/Admin/admin_main_page.dart';
import 'package:campus_connect/Auth/profile_setup_page.dart';
import 'package:campus_connect/Student/main_student_page.dart';
import 'package:campus_connect/Teacher/teacher_home_feed.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'login_page.dart';

// Auth Gate
// This is the root widget that decides where to send the user after app start.
// It listens to Supabase's auth stream and checks the profile to route correctly.

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Show loading while waiting for the auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final session = snapshot.data?.session;

        // Not logged in -> go to Login
        if (session == null) {
          return const LoginPage();
        }

        // Logged in -> check profile and route to the correct page
        return FutureBuilder(
          future: _getProfileAndRoute(),
          builder: (context, futureSnapshot) {
            if (futureSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // If something went wrong, send to login to be safe
            if (futureSnapshot.hasError) {
              return const LoginPage();
            }

            return futureSnapshot.data ?? const LoginPage();
          },
        );
      },
    );
  }

  // Fetches the profile and returns the correct home widget based on role
  Future<Widget> _getProfileAndRoute() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return const LoginPage();

    try {
      final profile = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      final role = profile['role'];
      final isApproved = profile['is_approved'] ?? true;

      if (role == 'student') {
        // Check if student has completed profile setup
        final studentRows = await _supabase
            .from('students')
            .select('id')
            .eq('id', user.id);

        if ((studentRows as List).isEmpty) {
          // No student row yet -> profile setup needed
          return ProfileSetupPage(role: 'student');
        }
        return const MainStudentPage();

      } else if (role == 'teacher') {
        // Check if teacher profile setup is done
        final teacherRows = await _supabase
            .from('teachers')
            .select('id')
            .eq('id', user.id);

        if ((teacherRows as List).isEmpty) {
          // No teacher row yet -> profile setup needed
          return ProfileSetupPage(role: 'teacher');
        }

        // Profile exists but not approved yet
        if (!isApproved) {
          return const WaitingApprovalPage();
        }

        return const TeacherHomeFeed();

      } else if (role == 'admin') {
        return const AdminMainPage();
      }

      // Unknown role -> login
      return const LoginPage();

    } catch (e) {
      // Profile doesn't exist yet (e.g., new user just registered)
      return const LoginPage();
    }
  }
}
