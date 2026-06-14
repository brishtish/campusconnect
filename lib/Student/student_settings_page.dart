import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart'; // import global themeNotifier
import '../Auth/login_page.dart';

class StudentSettingsPage extends StatefulWidget {
  const StudentSettingsPage({super.key});

  @override
  State<StudentSettingsPage> createState() => _StudentSettingsPageState();
}

class _StudentSettingsPageState extends State<StudentSettingsPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;

  bool _mutePosts = false;
  bool _muteGeneral = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final student = await _supabase
          .from('students')
          .select('mute_post_notifications, mute_general_notifications')
          .eq('id', user.id)
          .single();

      setState(() {
        _mutePosts = student['mute_post_notifications'] ?? false;
        _muteGeneral = student['mute_general_notifications'] ?? false;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateNotificationSettings(String column, bool value) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      await _supabase.from('students').update({column: value}).eq('id', user.id);
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Updated notification setting: $column to $value',
      });
    } catch (_) {}
  }

  Future<void> _changePassword() async {
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Change Password', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New Password'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm New Password'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final newPass = newPasswordController.text.trim();
                final confPass = confirmPasswordController.text.trim();

                if (newPass.isEmpty || confPass.isEmpty) return;

                if (newPass.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password must be at least 6 characters long!'), backgroundColor: Colors.red),
                  );
                  return;
                }

                if (newPass != confPass) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Passwords do not match!'), backgroundColor: Colors.red),
                  );
                  return;
                }

                Navigator.pop(context);
                setState(() => _isLoading = true);

                try {
                  // Update password in Supabase Auth
                  await _supabase.auth.updateUser(UserAttributes(password: newPass));

                  // Log activity
                  await _supabase.from('activity_logs').insert({
                    'user_id': _supabase.auth.currentUser!.id,
                    'email': _supabase.auth.currentUser!.email!,
                    'action': 'Changed account password',
                  });

                  setState(() => _isLoading = false);

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Password changed successfully!'), backgroundColor: Colors.green),
                    );
                  }
                } catch (e) {
                  setState(() => _isLoading = false);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to update password: $e'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 19, 103, 129)),
              child: const Text('Update Password', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout() async {
    final user = _supabase.auth.currentUser;
    if (user != null) {
      try {
        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Logged out from application',
        });
      } catch (_) {}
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userEmail = _supabase.auth.currentUser?.email ?? 'student@campus.com';

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black,
        title: Text(
          "Settings",
          style: GoogleFonts.poppins(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Information Section
            Text(
              "Account Information",
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: primaryColor),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Email Address", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                        Text(userEmail, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                    const Divider(height: 25),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Password", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                        Text("••••••••", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _changePassword,
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: primaryColor),
                        ),
                        icon: Icon(Icons.lock_outline, color: primaryColor, size: 16),
                        label: Text("Change Password", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            // Preferences Section
            Text(
              "Application Preferences",
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16, color: primaryColor),
            ),
            const SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.dark_mode_outlined, color: primaryColor),
                            const SizedBox(width: 12),
                            Text("Dark Theme", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        Switch(
                          value: themeNotifier.value == ThemeMode.dark,
                          onChanged: (val) {
                            setState(() {
                              themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                            });
                          },
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.notifications_paused_outlined, color: primaryColor),
                            const SizedBox(width: 12),
                            Text("Mute Task Post Alerts", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        Switch(
                          value: _mutePosts,
                          onChanged: (val) {
                            setState(() => _mutePosts = val);
                            _updateNotificationSettings('mute_post_notifications', val);
                          },
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.volume_off_outlined, color: primaryColor),
                            const SizedBox(width: 12),
                            Text("Mute General Alerts", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        Switch(
                          value: _muteGeneral,
                          onChanged: (val) {
                            setState(() => _muteGeneral = val);
                            _updateNotificationSettings('mute_general_notifications', val);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 35),

            // Logout Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[600],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text("Log Out", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
