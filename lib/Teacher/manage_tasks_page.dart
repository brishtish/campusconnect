import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'applicants_page.dart';
import 'create_task_page.dart';
import 't_task_details_page.dart';

class ManageTasksPage extends StatefulWidget {
  const ManageTasksPage({super.key});

  @override
  State<ManageTasksPage> createState() => _ManageTasksPageState();
}

class _ManageTasksPageState extends State<ManageTasksPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _myTasks = [];
  Map<String, int> _taskApplicantsCount = {};

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      // 1. Fetch teacher's posted tasks
      final tasks = await _supabase
          .from('tasks')
          .select()
          .eq('teacher_id', user.id)
          .order('created_at', ascending: false);

      final tasksList = List<Map<String, dynamic>>.from(tasks);
      final taskIds = tasksList.map((t) => t['id'].toString()).toList();

      final tempAppCounts = <String, int>{};

      // 2. Count applicants per task
      if (taskIds.isNotEmpty) {
        final apps = await _supabase
            .from('applications')
            .select('task_id')
            .inFilter('task_id', taskIds);

        for (var app in apps as List) {
          final tId = app['task_id'].toString();
          tempAppCounts[tId] = (tempAppCounts[tId] ?? 0) + 1;
        }
      }

      setState(() {
        _myTasks = tasksList;
        _taskApplicantsCount = tempAppCounts;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading tasks: $e')),
        );
      }
    }
  }

  Future<void> _toggleTaskStatus(Map<String, dynamic> task) async {
    final bool isOpen = task['status'] == 'Open';
    final newStatus = isOpen ? 'Closed' : 'Open';
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);

    try {
      await _supabase
          .from('tasks')
          .update({'status': newStatus})
          .eq('id', task['id']);

      await _supabase.from('activity_logs').insert({
        'user_id': _supabase.auth.currentUser!.id,
        'email': _supabase.auth.currentUser!.email!,
        'action': 'Toggled task status: "${task['title']}" to $newStatus',
      });

      _loadTasks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Task status changed to: $newStatus'), backgroundColor: Colors.green),
        );
      }

      if (isOpen && mounted) {
        final bool? rateConfirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Text('Rate Student?', style: TextStyle(fontWeight: FontWeight.bold)),
            content: const Text('Would you like to rate the student?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Not Now', style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor),
                child: const Text('Yes', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );

        if (rateConfirm == true && mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ApplicantsPage(taskId: task['id'].toString(), initialTab: 1),
            ),
          ).then((_) => _loadTasks());
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to toggle status: $e')));
      }
    }
  }

  Future<void> _deleteTask(Map<String, dynamic> task) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to permanently delete "${task['title']}"? This will delete all student applications for this task.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _supabase.from('tasks').delete().eq('id', task['id']);

        // Log deletion
        await _supabase.from('activity_logs').insert({
          'user_id': _supabase.auth.currentUser!.id,
          'email': _supabase.auth.currentUser!.email!,
          'action': 'Deleted task opportunity: "${task['title']}"',
        });

        _loadTasks();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task deleted successfully!'), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
        }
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

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          "Manage Posted Tasks",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadTasks,
        child: _myTasks.isEmpty
            ? ListView(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
                      child: Text(
                        "You haven't posted any tasks yet.\nGo back to the dashboard to create one.",
                        style: GoogleFonts.poppins(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _myTasks.length,
                itemBuilder: (context, index) {
                  final task = _myTasks[index];
                  final String taskId = task['id'].toString();
                  final int appCount = _taskApplicantsCount[taskId] ?? 0;
                  final bool isOpen = task['status'] == 'Open';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TeacherTaskDetailsPage(task: task),
                                ),
                              ).then((_) => _loadTasks());
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title & Status
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        task['title'] ?? 'Untitled Task',
                                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: isOpen ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        task['status'] ?? 'Open',
                                        style: GoogleFonts.poppins(color: isOpen ? Colors.green : Colors.red, fontWeight: FontWeight.w600, fontSize: 11),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),

                                // Metadata
                                Text(
                                  "Posted on: ${_formatDateTime(task['created_at'])}",
                                  style: TextStyle(color: Colors.grey[500], fontSize: 10.5, fontStyle: FontStyle.italic),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Deadline: ${task['deadline']}",
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "$appCount applicant(s) applying",
                                  style: TextStyle(
                                    color: appCount > 0 ? primaryColor : Colors.grey[600],
                                    fontWeight: appCount > 0 ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 25),

                          // 4 Action Buttons Grid Row
                          Row(
                            children: [
                              // 1. Applicants
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => ApplicantsPage(taskId: taskId)),
                                    ).then((_) => _loadTasks());
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: const Text("Applicants", style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // 2. Close / Reopen
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _toggleTaskStatus(task),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: isOpen ? Colors.orange : Colors.green),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text(
                                    isOpen ? "Close Post" : "Reopen",
                                    style: TextStyle(color: isOpen ? Colors.orange : Colors.green, fontSize: 11.5, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // 3. Edit
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => CreateTaskPage(task: task)),
                                    ).then((_) => _loadTasks());
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: primaryColor),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: Text("Edit", style: TextStyle(color: primaryColor, fontSize: 11.5, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // 4. Delete
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _deleteTask(task),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red[600],
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: const Text("Delete", style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}