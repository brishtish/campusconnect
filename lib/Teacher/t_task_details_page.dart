import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'applicants_page.dart';
import 'create_task_page.dart';

class TeacherTaskDetailsPage extends StatefulWidget {
  final Map<String, dynamic> task;
  const TeacherTaskDetailsPage({super.key, required this.task});

  @override
  State<TeacherTaskDetailsPage> createState() => _TeacherTaskDetailsPageState();
}

class _TeacherTaskDetailsPageState extends State<TeacherTaskDetailsPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  Map<String, dynamic>? _taskData;
  Map<String, dynamic>? _teacherData;
  int _applicantsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadTaskDetails();
  }

  Future<void> _loadTaskDetails() async {
    try {
      final taskId = widget.task['id'].toString();

      // 1. Fetch latest task data
      final taskRes = await _supabase
          .from('tasks')
          .select()
          .eq('id', taskId)
          .single();

      // 2. Fetch teacher data
      final teacherRes = await _supabase
          .from('teachers')
          .select()
          .eq('id', taskRes['teacher_id'])
          .single();

      // 3. Count applicants
      final apps = await _supabase
          .from('applications')
          .select('id')
          .eq('task_id', taskId);

      setState(() {
        _taskData = taskRes;
        _teacherData = teacherRes;
        _applicantsCount = (apps as List).length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading task details: $e')),
        );
      }
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '—';
    try {
      final dt = DateTime.parse(dateString).toLocal();
      return "${dt.day}/${dt.month}/${dt.year}";
    } catch (_) {
      return '—';
    }
  }

  Future<void> _toggleTaskStatus() async {
    if (_taskData == null) return;
    final bool isOpen = _taskData!['status'] == 'Open';
    final newStatus = isOpen ? 'Closed' : 'Open';
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);

    setState(() => _isLoading = true);

    try {
      await _supabase
          .from('tasks')
          .update({'status': newStatus})
          .eq('id', _taskData!['id']);

      await _supabase.from('activity_logs').insert({
        'user_id': _supabase.auth.currentUser!.id,
        'email': _supabase.auth.currentUser!.email!,
        'action': 'Toggled task status: "${_taskData!['title']}" to $newStatus',
      });

      await _loadTaskDetails();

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
              builder: (context) => ApplicantsPage(taskId: _taskData!['id'].toString(), initialTab: 1),
            ),
          ).then((_) => _loadTaskDetails());
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to toggle status: $e')));
      }
    }
  }

  Future<void> _deleteTask() async {
    if (_taskData == null) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to permanently delete "${_taskData!['title']}"? This will delete all student applications for this task.'),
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
      setState(() => _isLoading = true);
      try {
        await _supabase.from('tasks').delete().eq('id', _taskData!['id']);

        // Log deletion
        await _supabase.from('activity_logs').insert({
          'user_id': _supabase.auth.currentUser!.id,
          'email': _supabase.auth.currentUser!.email!,
          'action': 'Deleted task opportunity: "${_taskData!['title']}"',
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task deleted successfully!'), backgroundColor: Colors.red),
          );
          Navigator.pop(context, true); // Pop back with success result
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete task: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_taskData == null) {
      return const Scaffold(body: Center(child: Text('Task not found')));
    }

    final task = _taskData!;
    final teacher = _teacherData;
    final isOwner = task['teacher_id'] == _supabase.auth.currentUser?.id;
    final isOpen = task['status'] == 'Open';
    final isUrgent = task['is_urgent'] == true;
    final skills = List<String>.from(task['required_skills'] ?? []);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true); // Notify caller page to refresh
        return false;
      },
      child: Scaffold(
        backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: isDark ? Colors.white : Colors.black,
          title: Text(
            "Task Details",
            style: GoogleFonts.poppins(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: IconButton(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Task Details Card
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isOpen ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              task['status'] ?? 'Open',
                              style: GoogleFonts.poppins(
                                color: isOpen ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          if (isUrgent)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                "URGENT",
                                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(
                        task['title'] ?? 'Untitled Task',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Posted: ${_formatDate(task['created_at'])} · Deadline: ${task['deadline'] ?? '—'}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const Divider(height: 25),
                      Text(
                        "Description",
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task['description'] ?? 'No description provided.',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey[800],
                          height: 1.5,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Skills Card
              if (skills.isNotEmpty) ...[
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Required Skills",
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: skills.map((s) => Chip(
                            label: Text(s),
                            backgroundColor: primaryColor.withOpacity(0.08),
                            labelStyle: TextStyle(color: primaryColor, fontSize: 11, fontWeight: FontWeight.bold),
                          )).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Owner Teacher Info Card
              if (teacher != null) ...[
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: primaryColor.withOpacity(0.1),
                      backgroundImage: (teacher['avatar'] ?? '').toString().startsWith('http')
                          ? NetworkImage(teacher['avatar'])
                          : null,
                      child: (teacher['avatar'] ?? '').toString().startsWith('http')
                          ? null
                          : Icon(Icons.person, color: primaryColor),
                    ),
                    title: Text(
                      teacher['name'] ?? 'Faculty Member',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "${teacher['designation'] ?? 'Professor'} · ${teacher['department'] ?? 'CS'}",
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
              ],

              // Management Options (Only shown if current teacher is the creator)
              if (isOwner) ...[
                Text(
                  "Manage Task",
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Applicants
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: primaryColor.withOpacity(0.1),
                            child: Icon(Icons.people, color: primaryColor),
                          ),
                          title: const Text("View Applicants", style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text("$_applicantsCount student application(s)"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => ApplicantsPage(taskId: task['id'].toString())),
                            ).then((_) => _loadTaskDetails());
                          },
                        ),
                        const Divider(height: 15),

                        // Close/Reopen
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: (isOpen ? Colors.orange : Colors.green).withOpacity(0.1),
                            child: Icon(isOpen ? Icons.lock_outline : Icons.lock_open_outlined, color: isOpen ? Colors.orange : Colors.green),
                          ),
                          title: Text(isOpen ? "Close Opportunity" : "Reopen Opportunity", style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(isOpen ? "Stop receiving applications" : "Allow students to apply"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: _toggleTaskStatus,
                        ),
                        const Divider(height: 15),

                        // Edit Details
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: primaryColor.withOpacity(0.1),
                            child: Icon(Icons.edit_outlined, color: primaryColor),
                          ),
                          title: const Text("Edit Task Details", style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: const Text("Modify title, description, deadline, or tags"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => CreateTaskPage(task: task)),
                            ).then((_) => _loadTaskDetails());
                          },
                        ),
                        const Divider(height: 15),

                        // Delete
                        ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.red.withOpacity(0.1),
                            child: const Icon(Icons.delete_outline, color: Colors.red),
                          ),
                          title: const Text("Delete Task Opportunity", style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                          subtitle: const Text("Permanently remove this task post"),
                          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                          onTap: _deleteTask,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
