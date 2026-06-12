import 'package:campus_connect/Student/main_student_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widget/input_field.dart';

// This page runs after a new user registers.
// It collects role-specific info and saves it to the 'students' or 'teachers' table.

class ProfileSetupPage extends StatefulWidget {
  final String role;
  const ProfileSetupPage({super.key, required this.role});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;

  // Student controllers
  final _studentIdController = TextEditingController();
  final _batchController = TextEditingController();
  final _departmentController = TextEditingController();
  final _sectionController = TextEditingController();
  final _semesterController = TextEditingController();
  final _bioController = TextEditingController();
  final _skillsController = TextEditingController(); // comma-separated

  // Teacher controllers
  final _designationController = TextEditingController();
  final _officeRoomController = TextEditingController();
  final _teacherDeptController = TextEditingController();

  @override
  void dispose() {
    _studentIdController.dispose();
    _batchController.dispose();
    _departmentController.dispose();
    _sectionController.dispose();
    _semesterController.dispose();
    _bioController.dispose();
    _skillsController.dispose();
    _designationController.dispose();
    _officeRoomController.dispose();
    _teacherDeptController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      if (widget.role == 'student') {
        // Parse skills from comma-separated text
        final skillsList = _skillsController.text
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();

        // Fetch the user's name from the profiles table
        final profileData = await _supabase
            .from('profiles')
            .select('name')
            .eq('id', user.id)
            .single();

        // Insert student-specific data into the students table
        await _supabase.from('students').insert({
          'id': user.id,
          'name': profileData['name'],
          'student_id': _studentIdController.text.trim(),
          'batch': _batchController.text.trim(),
          'department': _departmentController.text.trim(),
          'section': _sectionController.text.trim(),
          'semester': _semesterController.text.trim(),
          'bio': _bioController.text.trim(),
          'skills': skillsList,
        });

        // Log the action in activity_logs
        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Student profile setup completed',
        });

        // Navigate to the Student home page
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainStudentPage()),
           // (route) => false,
          );
        }

      } else if (widget.role == 'teacher') {
        // Fetch teacher name from profiles
        final profileData = await _supabase
            .from('profiles')
            .select('name')
            .eq('id', user.id)
            .single();

        // Insert teacher-specific data
        await _supabase.from('teachers').insert({
          'id': user.id,
          'name': profileData['name'],
          'designation': _designationController.text.trim(),
          'department': _teacherDeptController.text.trim(),
          'office_room': _officeRoomController.text.trim(),
        });

        // Log the action
        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Teacher profile setup completed — awaiting approval',
        });

        // Teacher must wait for admin approval before accessing the app
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const WaitingApprovalPage()),
              //(route) => false,
          );
        }
      }
    } catch (e) {
      // Show the actual error message so you know what went wrong
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isStudent = widget.role == 'student';
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Set Up Your Profile',
          style: GoogleFonts.concertOne(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isStudent ? 'Student Details' : 'Teacher Details',
              style: GoogleFonts.concertOne(
                fontSize: 22,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              isStudent
                  ? 'Fill in your academic details. You can update these later from your profile.'
                  : 'Fill in your faculty details. An admin will review and approve your account.',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 25),

            if (isStudent) ...[
              InputField(
                controller: _studentIdController,
                keyboardType: TextInputType.text,
                label: 'Student ID',
                hint: 'e.g. 211-15-3456',
                icon: Icons.badge,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _batchController,
                keyboardType: TextInputType.text,
                label: 'Batch',
                hint: 'e.g. 53',
                icon: Icons.groups,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _departmentController,
                keyboardType: TextInputType.text,
                label: 'Department',
                hint: 'e.g. CSE',
                icon: Icons.account_balance,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _sectionController,
                keyboardType: TextInputType.text,
                label: 'Section',
                hint: 'e.g. A',
                icon: Icons.group_work,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _semesterController,
                keyboardType: TextInputType.text,
                label: 'Semester',
                hint: 'e.g. 5th',
                icon: Icons.calendar_today,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _skillsController,
                keyboardType: TextInputType.text,
                label: 'Skills',
                hint: 'e.g. Python, UI Design, Data Analysis',
                icon: Icons.star,
                validator: (v) => null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _bioController,
                keyboardType: TextInputType.multiline,
                label: 'Short Bio (optional)',
                hint: 'Tell teachers a bit about yourself...',
                icon: Icons.info_outline,
                validator: (v) => null,
              ),
            ] else ...[
              InputField(
                controller: _designationController,
                keyboardType: TextInputType.text,
                label: 'Designation',
                hint: 'e.g. Assistant Professor',
                icon: Icons.work,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _teacherDeptController,
                keyboardType: TextInputType.text,
                label: 'Department',
                hint: 'e.g. CSE',
                icon: Icons.account_balance,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 15),
              InputField(
                controller: _officeRoomController,
                keyboardType: TextInputType.text,
                label: 'Office Room',
                hint: 'e.g. Room 412, Building B',
                icon: Icons.meeting_room,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
            ],

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _isLoading ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text(
                      'Save & Continue',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// WaitingApprovalPage — shown to teachers pending admin approval
// ─────────────────────────────────────────────────────────────────────────────
class WaitingApprovalPage extends StatelessWidget {
  const WaitingApprovalPage({super.key});

  Future<void> _logout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const _LoginRedirect()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.hourglass_top_rounded,
                size: 80,
                color: Color.fromARGB(255, 19, 103, 129),
              ),
              const SizedBox(height: 20),
              Text(
                'Awaiting Approval',
                style: GoogleFonts.concertOne(
                  fontSize: 26,
                  color: const Color.fromARGB(255, 19, 103, 129),
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Your teacher account is under review by the admin. You will be able to log in once it is approved.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              const SizedBox(height: 30),
              OutlinedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Internal redirect helper — avoids circular import with login_page
class _LoginRedirect extends StatefulWidget {
  const _LoginRedirect();
  @override
  State<_LoginRedirect> createState() => _LoginRedirectState();
}

class _LoginRedirectState extends State<_LoginRedirect> {
  @override
  void initState() {
    super.initState();
    // AuthGate in main.dart will detect the signed-out state and show LoginPage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.pushNamedAndRemoveUntil(context, '/', (r) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
