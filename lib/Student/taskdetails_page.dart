import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TaskDetailsPage extends StatefulWidget {
  final Map<String, dynamic> task;
  const TaskDetailsPage({super.key, required this.task});

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  bool _isApplied = false;
  bool _isBookmarked = false;
  Map<String, dynamic>? _teacherData;
  List<String> _flaggedTasks = [];

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final taskId = widget.task['id'].toString();

      // 1. Fetch teacher details
      final teacher = await _supabase
          .from('teachers')
          .select()
          .eq('id', widget.task['teacher_id'])
          .single();

      // 2. Fetch student's flagged tasks
      final student = await _supabase
          .from('students')
          .select('flagged_tasks')
          .eq('id', user.id)
          .single();

      // 3. Check if already applied
      final apps = await _supabase
          .from('applications')
          .select('id')
          .eq('student_id', user.id)
          .eq('task_id', taskId);

      final flagged = List<String>.from(student['flagged_tasks'] ?? []);

      setState(() {
        _teacherData = teacher;
        _flaggedTasks = flagged;
        _isBookmarked = flagged.contains(taskId);
        _isApplied = (apps as List).isNotEmpty;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading details: $e')),
        );
      }
    }
  }

  Future<void> _toggleBookmark() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final taskId = widget.task['id'].toString();
    final updatedFlagged = List<String>.from(_flaggedTasks);

    if (updatedFlagged.contains(taskId)) {
      updatedFlagged.remove(taskId);
      setState(() => _isBookmarked = false);
    } else {
      updatedFlagged.add(taskId);
      setState(() => _isBookmarked = true);
    }

    _flaggedTasks = updatedFlagged;

    try {
      await _supabase.from('students').update({'flagged_tasks': updatedFlagged}).eq('id', user.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update bookmark: $e')),
        );
      }
    }
  }

  Future<void> _confirmApply() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Apply for Task', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to apply for "${widget.task['title']}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 19, 103, 129),
            ),
            child: const Text('Yes, Apply', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _applyForTask();
    }
  }

  Future<void> _applyForTask() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // Fetch the student's name
      final profile = await _supabase
          .from('profiles')
          .select('name')
          .eq('id', user.id)
          .single();

      // 1. Insert application
      await _supabase.from('applications').insert({
        'task_id': widget.task['id'],
        'student_id': user.id,
        'status': 'Pending',
      });

      // 2. Send notification to teacher
      await _supabase.from('notifications').insert({
        'user_id': widget.task['teacher_id'],
        'title': 'New Applicant',
        'description': '${profile['name']} has applied for "${widget.task['title']}"',
        'type': 'info',
        'task_id': widget.task['id'].toString(),
      });

      // 3. Log activity
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Applied for task: ${widget.task['title']}',
      });

      setState(() {
        _isApplied = true;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Applied successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Application failed: $e'), backgroundColor: Colors.red),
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

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final requiredSkills = List<String>.from(widget.task['required_skills'] ?? []);

    return WillPopScope(
      onWillPop: () async {
        Navigator.pop(context, true); // Always notify home page to refresh
        return false;
      },
      child: Scaffold(
        backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            onPressed: () => Navigator.pop(context, true),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          title: Text(
            "Task Details",
            style: GoogleFonts.poppins(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: _toggleBookmark,
              icon: Icon(
                _isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(width: 10),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TITLE + STATUS
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.task['is_urgent'] == true)
                                  Container(
                                    margin: const EdgeInsets.only(bottom: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.red[50],
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'URGENT',
                                      style: TextStyle(
                                        color: Colors.red,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                Text(
                                  widget.task['title'] ?? 'Untitled Task',
                                  style: GoogleFonts.poppins(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              widget.task['status'] ?? 'Open',
                              style: GoogleFonts.poppins(
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // TEACHER INFO
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: primaryColor,
                            child: Text(
                              (widget.task['teacher_name'] ?? 'T')[0].toUpperCase(),
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.task['teacher_name'] ?? 'Faculty Member',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  '${_teacherData?['designation'] ?? 'Professor'} • Dept: ${_teacherData?['department'] ?? 'CS'}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  'Office Room: ${_teacherData?['office_room'] ?? 'N/A'}',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[500],
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.email, size: 12, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(
                                      _teacherData?['contact_email'] ?? 'No contact email provided',
                                      style: GoogleFonts.poppins(color: Colors.grey, fontSize: 11),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.phone, size: 12, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Text(
                                      _teacherData?['contact_number'] ?? 'No contact number provided',
                                      style: GoogleFonts.poppins(color: Colors.grey, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Posted on: ${_formatDateTime(widget.task['created_at'])}",
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 10.5,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const Divider(height: 30),

                      // DESCRIPTION
                      Text(
                        "Description",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.task['description'] ?? 'No description provided.',
                        style: GoogleFonts.poppins(
                          color: isDark ? Colors.white70 : Colors.grey[700],
                          height: 1.6,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 25),

                      // SKILLS
                      if (requiredSkills.isNotEmpty) ...[
                        Text(
                          "Required Skills",
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: requiredSkills.map((skill) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: primaryColor.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                skill,
                                style: GoogleFonts.poppins(
                                  color: primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 25),
                      ],

                      // DEADLINE
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey[800] : Colors.grey[100],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_month_rounded, color: primaryColor, size: 24),
                            const SizedBox(width: 15),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Application Deadline",
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[500],
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.task['deadline'] ?? 'N/A',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // APPLY BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: _isApplied ? null : _confirmApply,
                          icon: Icon(
                            _isApplied ? Icons.check : Icons.send,
                            color: Colors.white,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _isApplied ? Colors.green : primaryColor,
                            disabledBackgroundColor: Colors.green[600],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          label: Text(
                            _isApplied ? "Applied" : "Apply Now",
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
