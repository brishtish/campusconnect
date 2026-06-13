import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'taskdetails_page.dart';

class MyApplicationsPage extends StatefulWidget {
  const MyApplicationsPage({super.key});

  @override
  State<MyApplicationsPage> createState() => _MyApplicationsPageState();
}

class _MyApplicationsPageState extends State<MyApplicationsPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;

  List<Map<String, dynamic>> _pendingApps = [];
  List<Map<String, dynamic>> _acceptedApps = [];
  List<Map<String, dynamic>> _rejectedApps = [];
  List<Map<String, dynamic>> _savedTasks = [];

  @override
  void initState() {
    super.initState();
    _loadApplications();
  }

  Future<void> _loadApplications() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      // 1. Fetch applications with task details using simple select
      final apps = await _supabase
          .from('applications')
          .select('*, tasks(*)')
          .eq('student_id', user.id);

      final appsList = apps as List;
      final pending = <Map<String, dynamic>>[];
      final accepted = <Map<String, dynamic>>[];
      final rejected = <Map<String, dynamic>>[];

      for (var app in appsList) {
        final taskData = app['tasks'] as Map<String, dynamic>?;
        if (taskData == null) continue;

        final mapped = {
          'app_id': app['id'],
          'status': app['status'],
          'applied_at': app['created_at'],
          'rating': app['rating'],
          'task': taskData,
        };

        if (app['status'] == 'Pending') {
          pending.add(mapped);
        } else if (app['status'] == 'Accepted') {
          accepted.add(mapped);
        } else if (app['status'] == 'Rejected') {
          rejected.add(mapped);
        }
      }

      // 2. Fetch flagged/saved tasks
      final student = await _supabase
          .from('students')
          .select('flagged_tasks')
          .eq('id', user.id)
          .single();

      final flaggedIds = List<String>.from(student['flagged_tasks'] ?? []);

      final saved = <Map<String, dynamic>>[];
      if (flaggedIds.isNotEmpty) {
        final tasks = await _supabase
            .from('tasks')
            .select()
            .inFilter('id', flaggedIds);
        
        saved.addAll(List<Map<String, dynamic>>.from(tasks));
      }

      setState(() {
        _pendingApps = pending;
        _acceptedApps = accepted;
        _rejectedApps = rejected;
        _savedTasks = saved;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading applications: $e')),
        );
      }
    }
  }

  String _formatDateTime(String timestamp) {
    try {
      final dt = DateTime.parse(timestamp).toLocal();
      final pad = (int n) => n.toString().padLeft(2, '0');
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year} at ${pad(hour)}:${pad(dt.minute)} $ampm';
    } catch (e) {
      return timestamp;
    }
  }

  Widget _buildApplicationList(List<Map<String, dynamic>> apps, String emptyMessage, Color statusColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (apps.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            emptyMessage,
            style: GoogleFonts.poppins(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: apps.length,
      padding: const EdgeInsets.all(12),
      itemBuilder: (context, index) {
        final app = apps[index];
        final task = app['task'] as Map<String, dynamic>;
        final String title = task['title'] ?? 'Untitled';
        final String teacher = task['teacher_name'] ?? 'Faculty';
        final String date = task['created_at'] ?? '';
        final String deadline = task['deadline'] ?? '';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TaskDetailsPage(task: task)),
              );
              if (result == true) {
                _loadApplications();
              }
            },
            title: Text(
              title,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 5),
                Text('Posted by: $teacher', style: TextStyle(color: isDark ? Colors.white70 : Colors.grey[700], fontSize: 12)),
                if (date.isNotEmpty)
                  Text('Posted on: ${_formatDateTime(date)}', style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[500], fontSize: 10.5, fontStyle: FontStyle.italic)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Deadline: $deadline', style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        app['status'],
                        style: GoogleFonts.poppins(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                if (app['status'] == 'Accepted' && app['rating'] != null) ...[
                  const Divider(height: 15),
                  Row(
                    children: [
                      const Text('Your Rating: ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      Icon(Icons.star, color: Colors.amber[600], size: 16),
                      Text(' ${app['rating']} / 5.0', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSavedList() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);

    if (_savedTasks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            "No bookmarked tasks yet. You can flag tasks on the home feed to save them here.",
            style: GoogleFonts.poppins(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _savedTasks.length,
      padding: const EdgeInsets.all(12),
      itemBuilder: (context, index) {
        final task = _savedTasks[index];
        final String title = task['title'] ?? 'Untitled';
        final String teacher = task['teacher_name'] ?? 'Faculty';
        final String date = task['created_at'] ?? '';
        final String deadline = task['deadline'] ?? '';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            onTap: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TaskDetailsPage(task: task)),
              );
              if (result == true) {
                _loadApplications();
              }
            },
            title: Text(
              title,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 5),
                Text('Posted by: $teacher', style: TextStyle(color: isDark ? Colors.white70 : Colors.grey[700], fontSize: 12)),
                if (date.isNotEmpty)
                  Text('Posted on: ${_formatDateTime(date)}', style: TextStyle(color: isDark ? Colors.white60 : Colors.grey[500], fontSize: 10.5, fontStyle: FontStyle.italic)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Deadline: $deadline', style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        "Saved",
                        style: GoogleFonts.poppins(color: primaryColor, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            "My Applications",
            style: GoogleFonts.poppins(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: TabBar(
            isScrollable: true,
            labelColor: const Color.fromARGB(255, 19, 103, 129),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color.fromARGB(255, 19, 103, 129),
            tabs: const [
              Tab(text: "Pending"),
              Tab(text: "Accepted"),
              Tab(text: "Rejected"),
              Tab(text: "Saved"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            RefreshIndicator(
              onRefresh: _loadApplications,
              child: _buildApplicationList(_pendingApps, "No pending applications at the moment.", Colors.orange),
            ),
            RefreshIndicator(
              onRefresh: _loadApplications,
              child: _buildApplicationList(_acceptedApps, "You haven't been accepted to any tasks yet.", Colors.green),
            ),
            RefreshIndicator(
              onRefresh: _loadApplications,
              child: _buildApplicationList(_rejectedApps, "No rejected applications.", Colors.red),
            ),
            RefreshIndicator(
              onRefresh: _loadApplications,
              child: _buildSavedList(),
            ),
          ],
        ),
      ),
    );
  }
}
