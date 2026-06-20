import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Admin Home Page
// Displays summary metrics: total students, total approved teachers,
// total pending teachers, and total open tasks.

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  String _adminName = 'Admin';

  int _totalStudents = 0;
  int _approvedTeachers = 0;
  int _pendingTeachers = 0;
  int _openTasks = 0;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    try {
      final user = _supabase.auth.currentUser;
      String name = 'Admin';
      if (user != null) {
        final profileData = await _supabase
            .from('profiles')
            .select('name')
            .eq('id', user.id)
            .single();
        if (profileData['name'] != null) {
          name = profileData['name'];
        }
      }

      // Count students
      final students = await _supabase.from('students').select('id');
      // Count approved teachers (is_approved = true)
      final approvedTeachers = await _supabase
          .from('profiles')
          .select('id')
          .eq('role', 'teacher')
          .eq('is_approved', true);
      // Count pending teachers
      final pendingTeachers = await _supabase
          .from('profiles')
          .select('id')
          .eq('role', 'teacher')
          .eq('is_approved', false);
      // Count open tasks
      final tasks = await _supabase
          .from('tasks')
          .select('id')
          .eq('status', 'Open');

      setState(() {
        _totalStudents = (students as List).length;
        _approvedTeachers = (approvedTeachers as List).length;
        _pendingTeachers = (pendingTeachers as List).length;
        _openTasks = (tasks as List).length;
        _adminName = name;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Admin Overview',
          style: GoogleFonts.concertOne(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadMetrics,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Welcome banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, const Color.fromARGB(255, 10, 60, 80)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, $_adminName 🛡️',
                          style: GoogleFonts.concertOne(
                            fontSize: 22,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Here\'s a live summary of your campus platform.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'Platform Metrics',
                    style: GoogleFonts.concertOne(fontSize: 17, color: primaryColor),
                  ),
                  const SizedBox(height: 12),

                  // Metrics grid
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildMetricCard(
                        icon: Icons.school,
                        label: 'Total Students',
                        value: '$_totalStudents',
                        color: Colors.blue,
                      ),
                      _buildMetricCard(
                        icon: Icons.how_to_reg,
                        label: 'Approved Teachers',
                        value: '$_approvedTeachers',
                        color: Colors.green,
                      ),
                      _buildMetricCard(
                        icon: Icons.pending_actions,
                        label: 'Pending Approvals',
                        value: '$_pendingTeachers',
                        color: _pendingTeachers > 0 ? Colors.orange : Colors.grey,
                      ),
                      _buildMetricCard(
                        icon: Icons.task_alt,
                        label: 'Open Tasks',
                        value: '$_openTasks',
                        color: Colors.purple,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Pending approval alert
                  if (_pendingTeachers > 0)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        border: Border.all(color: Colors.orange),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber, color: Colors.orange),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$_pendingTeachers teacher(s) are awaiting your approval. Go to the "Approve" tab.',
                              style: const TextStyle(color: Colors.orange, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
