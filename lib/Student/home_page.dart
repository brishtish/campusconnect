import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'taskdetails_page.dart';
import '../deadline_checker.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  String _studentName = 'Student';
  String _avatarUrl = '';
  bool _isAvailable = true;
  bool _inCampus = true;
  List<String> _flaggedTasks = [];

  List<Map<String, dynamic>> _allTasks = [];
  List<Map<String, dynamic>> _filteredTasks = [];
  Set<String> _appliedTaskIds = {};

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // Run background check for deadline reminders
      await DeadlineChecker.checkAndTriggerNotifications(_supabase, user.id, false);

      // 1. Get profile name
      final profile = await _supabase
          .from('profiles')
          .select('name')
          .eq('id', user.id)
          .single();

      // 2. Get student details (availability, location, bookmarks)
      final student = await _supabase
          .from('students')
          .select()
          .eq('id', user.id)
          .single();

      // 3. Get all open tasks
      final tasks = await _supabase
          .from('tasks')
          .select()
          .eq('status', 'Open')
          .order('created_at', ascending: false);

      // 4. Get student's applications
      final apps = await _supabase
          .from('applications')
          .select('task_id')
          .eq('student_id', user.id);

      final flagged = List<String>.from(student['flagged_tasks'] ?? []);
      final appliedIds = (apps as List).map((a) => a['task_id'].toString()).toSet();

      setState(() {
        _studentName = profile['name'] ?? 'Student';
        _avatarUrl = student['avatar'] ?? '';
        _isAvailable = student['is_available'] ?? true;
        _inCampus = student['in_campus'] ?? true;
        _flaggedTasks = flagged;
        _allTasks = List<Map<String, dynamic>>.from(tasks);
        _filteredTasks = _allTasks;
        _appliedTaskIds = appliedIds;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredTasks = _allTasks;
      } else {
        _filteredTasks = _allTasks.where((task) {
          final title = (task['title'] ?? '').toString().toLowerCase();
          final desc = (task['description'] ?? '').toString().toLowerCase();
          final skills = List<String>.from(task['required_skills'] ?? [])
              .map((s) => s.toLowerCase())
              .toList();

          return title.contains(query) ||
              desc.contains(query) ||
              skills.any((s) => s.contains(query));
        }).toList();
      }
    });
  }

  Future<void> _toggleAvailability(bool val) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _isAvailable = val);
    try {
      await _supabase.from('students').update({'is_available': val}).eq('id', user.id);
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Toggled availability status to: $val',
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _toggleCampusLocation(bool val) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _inCampus = val);
    try {
      await _supabase.from('students').update({'in_campus': val}).eq('id', user.id);
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Toggled in-campus status to: $val',
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _toggleBookmark(String taskId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final updatedFlagged = List<String>.from(_flaggedTasks);
    if (updatedFlagged.contains(taskId)) {
      updatedFlagged.remove(taskId);
    } else {
      updatedFlagged.add(taskId);
    }

    setState(() => _flaggedTasks = updatedFlagged);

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

  Future<void> _confirmApply(Map<String, dynamic> task) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Apply for Task', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to apply for "${task['title']}"?'),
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
      await _applyForTask(task);
    }
  }

  Future<void> _applyForTask(Map<String, dynamic> task) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // 1. Insert application
      await _supabase.from('applications').insert({
        'task_id': task['id'],
        'student_id': user.id,
        'status': 'Pending',
      });

      // 2. Send notification to teacher
      await _supabase.from('notifications').insert({
        'user_id': task['teacher_id'],
        'title': 'New Applicant',
        'description': '$_studentName has applied for "${task['title']}"',
        'type': 'info',
        'task_id': task['id'].toString(),
      });

      // 3. Log activity
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Applied for task: ${task['title']}',
      });

      setState(() {
        _appliedTaskIds.add(task['id'].toString());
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

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 110,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: primaryColor,
              backgroundImage: _avatarUrl.startsWith('http') ? NetworkImage(_avatarUrl) : null,
              child: _avatarUrl.startsWith('http')
                  ? null
                  : const Icon(Icons.person, size: 20, color: Colors.white),
            ),
            const SizedBox(height: 8),
            Text(
              "Hello, ${_studentName.split(' ').first}! 👋",
              style: GoogleFonts.concertOne(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 24,
              ),
            ),
            Text(
              "Find your next campus opportunity",
              style: GoogleFonts.poppins(
                color: isDark ? Colors.white70 : Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 10),
              // Availability & Location Switches Card
              Card(
                elevation: 2,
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
                              Icon(Icons.check_circle_outline, color: primaryColor),
                              const SizedBox(width: 10),
                              Text(
                                "Available for Tasks",
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          Switch(
                            value: _isAvailable,
                            onChanged: _toggleAvailability,
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.school_outlined, color: primaryColor),
                              const SizedBox(width: 10),
                              Text(
                                "In Campus",
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                          Switch(
                            value: _inCampus,
                            onChanged: _toggleCampusLocation,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Search Bar
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search tasks by title, details, or skills...',
                  hintStyle: GoogleFonts.poppins(fontSize: 13),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
              const SizedBox(height: 15),

              // Available Tasks Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Available Tasks",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "${_filteredTasks.length} found",
                    style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Tasks Feed List
              Expanded(
                child: _filteredTasks.isEmpty
                    ? Center(
                        child: Text(
                          "No open tasks available at the moment.",
                          style: GoogleFonts.poppins(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredTasks.length,
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          final task = _filteredTasks[index];
                          final taskId = task['id'].toString();
                          final isApplied = _appliedTaskIds.contains(taskId);
                          final isBookmarked = _flaggedTasks.contains(taskId);
                          final requiredSkills = List<String>.from(task['required_skills'] ?? []);

                          return Card(
                            margin: const EdgeInsets.only(bottom: 14),
                            elevation: 1.5,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => TaskDetailsPage(task: task),
                                  ),
                                );
                                if (result == true) {
                                  _loadData();
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title + Bookmark Button
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              if (task['is_urgent'] == true)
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
                                                task['title'] ?? 'Untitled Task',
                                                style: GoogleFonts.poppins(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          constraints: const BoxConstraints(),
                                          padding: EdgeInsets.zero,
                                          onPressed: () => _toggleBookmark(taskId),
                                          icon: Icon(
                                            isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                                            color: isBookmarked ? primaryColor : Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),

                                    // Posted By
                                    Text(
                                      "Posted by: ${task['teacher_name'] ?? 'Faculty'}",
                                      style: GoogleFonts.poppins(
                                        color: isDark ? Colors.white70 : Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                    ),

                                    // Time stamp
                                    Text(
                                      "Posted on: ${_formatDateTime(task['created_at'])}",
                                      style: TextStyle(
                                        color: isDark ? Colors.white60 : Colors.grey[500],
                                        fontSize: 10,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Skills required
                                    if (requiredSkills.isNotEmpty) ...[
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: requiredSkills.map((skill) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: primaryColor.withOpacity(0.08),
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              skill,
                                              style: TextStyle(
                                                color: primaryColor,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                      const SizedBox(height: 10),
                                    ],

                                    // Deadline & Apply button Row
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey),
                                            const SizedBox(width: 6),
                                            Text(
                                              "Deadline: ${task['deadline']}",
                                              style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 11),
                                            ),
                                          ],
                                        ),
                                        ElevatedButton.icon(
                                          onPressed: isApplied ? null : () => _confirmApply(task),
                                          icon: Icon(
                                            isApplied ? Icons.check : Icons.send,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: isApplied ? Colors.green : primaryColor,
                                            disabledBackgroundColor: Colors.green[600],
                                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                          ),
                                          label: Text(
                                            isApplied ? "Applied" : "Apply",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
