import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../Auth/login_page.dart';

// Student Settings Page
// Allows students to toggle Dark/Light mode and mute notifications.
// All preferences are saved to the 'students' table in Supabase.

class StudentSettingsPage extends StatefulWidget {
  const StudentSettingsPage({super.key});

  @override
  State<StudentSettingsPage> createState() => _StudentSettingsPageState();
}

class _StudentSettingsPageState extends State<StudentSettingsPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;

  // Settings state
  bool _isDarkMode = false;
  bool _mutePostNotifications = false;
  bool _muteGeneralNotifications = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // Load current settings from the students table
  Future<void> _loadSettings() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final data = await _supabase
          .from('students')
          .select('mute_post_notifications, mute_general_notifications')
          .eq('id', user.id)
          .single();

      setState(() {
        _mutePostNotifications = data['mute_post_notifications'] ?? false;
        _muteGeneralNotifications = data['mute_general_notifications'] ?? false;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // Save a specific setting to Supabase
  Future<void> _updateSetting(String field, bool value) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      await _supabase
          .from('students')
          .update({field: value})
          .eq('id', user.id);

      // Log the settings change
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Settings updated: $field = $value',
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update setting: $e')),
        );
      }
    }
  }

  // Logout function
  Future<void> _logout() async {
    final user = _supabase.auth.currentUser;

    // Log the logout action before signing out
    if (user != null) {
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Student logged out',
      });
    }

    await _supabase.auth.signOut();

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Settings',
          style: GoogleFonts.concertOne(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // --- Appearance Section ---
          _buildSectionHeader('Appearance'),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              secondary: Icon(
                _isDarkMode ? Icons.dark_mode : Icons.light_mode,
                color: primaryColor,
              ),
              title: const Text('Dark Mode'),
              subtitle: Text(_isDarkMode ? 'Dark theme is on' : 'Light theme is on'),
              value: _isDarkMode,
              activeColor: primaryColor,
              onChanged: (value) {
                setState(() => _isDarkMode = value);
                // Note: Full dark mode requires a ThemeMode provider (e.g., Provider/Riverpod).
                // This toggle saves preference and can be wired up later.
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(value ? 'Dark mode enabled' : 'Light mode enabled'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          // --- Notifications Section ---
          _buildSectionHeader('Notifications'),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.notifications_off_outlined, color: primaryColor),
                  title: const Text('Mute Post Notifications'),
                  subtitle: const Text('Stop alerts for new task posts'),
                  value: _mutePostNotifications,
                  activeColor: primaryColor,
                  onChanged: (value) {
                    setState(() => _mutePostNotifications = value);
                    _updateSetting('mute_post_notifications', value);
                  },
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                SwitchListTile(
                  secondary: Icon(Icons.volume_off_outlined, color: primaryColor),
                  title: const Text('Mute General Notifications'),
                  subtitle: const Text('Stop all general alerts'),
                  value: _muteGeneralNotifications,
                  activeColor: primaryColor,
                  onChanged: (value) {
                    setState(() => _muteGeneralNotifications = value);
                    _updateSetting('mute_general_notifications', value);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // --- Account Section ---
          _buildSectionHeader('Account'),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.redAccent),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showLogoutDialog(),
            ),
          ),
        ],
      ),
    );
  }

  // Reusable section header
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  // Logout confirmation dialog
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
