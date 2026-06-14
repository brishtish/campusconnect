import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'applicants_page.dart';
import 'create_task_page.dart';
import 'manage_tasks_page.dart';
import 't_notifications.dart';
import 't_profile_page.dart';
import 'students_profile_page.dart'; // To view student profiles
import 't_task_details_page.dart'; // import details page

class THomePage extends StatefulWidget {
  const THomePage({super.key});

  @override
  State<THomePage> createState() => _THomePageState();
}

class _THomePageState extends State<THomePage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  String _teacherName = 'Teacher';
  int _totalTasks = 0;
  int _totalApplicants = 0;

  List<Map<String, dynamic>> _myTasks = [];
  Map<String, int> _taskApplicantsCount = {};

  // Student Search variables
  List<Map<String, dynamic>> _allStudents = [];
  List<Map<String, dynamic>> _filteredStudents = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    _searchController.addListener(_onStudentSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // 1. Fetch teacher name
      final profile = await _supabase
          .from('profiles')
          .select('name')
          .eq('id', user.id)
          .single();

      // 2. Fetch all tasks posted by this teacher
      final tasks = await _supabase
          .from('tasks')
          .select()
          .eq('teacher_id', user.id)
          .order('created_at', ascending: false);

      final tasksList = List<Map<String, dynamic>>.from(tasks);
      final taskIds = tasksList.map((t) => t['id'].toString()).toList();

      // 3. Fetch applications for these tasks to count applicants
      int totalApps = 0;
      final tempAppCounts = <String, int>{};

      if (taskIds.isNotEmpty) {
        final apps = await _supabase
            .from('applications')
            .select('task_id')
            .inFilter('task_id', taskIds);

        final appsList = apps as List;
        totalApps = appsList.length;

        for (var app in appsList) {
          final tId = app['task_id'].toString();
          tempAppCounts[tId] = (tempAppCounts[tId] ?? 0) + 1;
        }
      }

      // 4. Fetch all available students for the student search section
      final students = await _supabase
          .from('students')
          .select()
          .eq('is_available', true);

      setState(() {
        _teacherName = profile['name'] ?? 'Teacher';
        _myTasks = tasksList;
        _totalTasks = tasksList.length;
        _totalApplicants = totalApps;
        _taskApplicantsCount = tempAppCounts;
        _allStudents = List<Map<String, dynamic>>.from(students);
        _filteredStudents = _allStudents;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Dashboard error: $e')),
        );
      }
    }
  }

  void _onStudentSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredStudents = _allStudents;
      } else {
        _filteredStudents = _allStudents.where((student) {
          final name = (student['name'] ?? '').toString().toLowerCase();
          final dept = (student['department'] ?? '').toString().toLowerCase();
          final skills = List<String>.from(student['skills'] ?? [])
              .map((s) => s.toLowerCase())
              .toList();

          return name.contains(query) ||
              dept.contains(query) ||
              skills.any((s) => s.contains(query));
        }).toList();
      }
    });
  }

  void _onStudentTap(Map<String, dynamic> student) {
    Navigator.push(
      context,
      MaterialPageRoute(
        // Pass the student data to the student profile page in Teacher folder
        builder: (context) => StudentProfilePage(student: student),
      ),
    ).then((_) => _loadDashboardData());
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
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hello, ${_teacherName.split(' ').first}! 👋",
              style: GoogleFonts.concertOne(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 24,
              ),
            ),
            Text(
              "Teacher Dashboard",
              style: GoogleFonts.poppins(
                color: isDark ? Colors.white70 : Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TNotifications()),
              ).then((_) => _loadDashboardData());
            },
            icon: Icon(
              Icons.notifications_none_rounded,
              color: isDark ? Colors.white : Colors.black,
              size: 26,
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),

              // Statistics Metrics
              Row(
                children: [
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            Icon(Icons.task_alt_rounded, size: 36, color: primaryColor),
                            const SizedBox(height: 8),
                            Text(
                              "$_totalTasks",
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Tasks Posted",
                              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            const Icon(Icons.people_alt_rounded, size: 36, color: Colors.deepPurple),
                            const SizedBox(height: 8),
                            Text(
                              "$_totalApplicants",
                              style: GoogleFonts.poppins(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Total Applicants",
                              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Standard Dashboard Action Buttons Column
              Card(
                elevation: 1.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const CreateTaskPage()),
                            ).then((_) => _loadDashboardData());
                          },
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text("Create Task", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const ManageTasksPage()),
                                ).then((_) => _loadDashboardData());
                              },
                              icon: Icon(Icons.folder_copy, color: primaryColor, size: 18),
                              label: Text("Manage Tasks", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: primaryColor),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => const TProfilePage()),
                                ).then((_) => _loadDashboardData());
                              },
                              icon: Icon(Icons.person, color: primaryColor, size: 18),
                              label: Text("Profile Info", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: primaryColor),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Student Search Section
              Text(
                "Search Available Students",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search students by skill or department...",
                  hintStyle: GoogleFonts.poppins(fontSize: 13),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: isDark ? Colors.grey[800] : Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
              ),
              const SizedBox(height: 10),

              // Filtered Student List Preview
              if (_searchController.text.trim().isNotEmpty) ...[
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Container(
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: _filteredStudents.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(20),
                            child: Center(child: Text("No matching available students.", style: TextStyle(color: Colors.grey[500]))),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: _filteredStudents.length,
                            itemBuilder: (context, index) {
                              final student = _filteredStudents[index];
                              final sSkills = List<String>.from(student['skills'] ?? []);

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: primaryColor.withOpacity(0.1),
                                  child: Text((student['name'] ?? 'S')[0].toUpperCase(), style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                                ),
                                title: Text(student['name'] ?? 'Student', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                subtitle: Text("${student['department'] ?? 'CS'} • Skills: ${sSkills.join(', ')}", maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => _onStudentTap(student),
                              );
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // Posted Tasks Section
              Text(
                "My Posted Tasks",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              _myTasks.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 30),
                        child: Text(
                          "You haven't posted any tasks yet.",
                          style: GoogleFonts.poppins(color: Colors.grey),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _myTasks.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        final task = _myTasks[index];
                        final String tId = task['id'].toString();
                        final int appCount = _taskApplicantsCount[tId] ?? 0;
                        final bool isOpen = task['status'] == 'Open';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 14),
                          elevation: 1.5,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TeacherTaskDetailsPage(task: task),
                                ),
                              ).then((_) => _loadDashboardData());
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          task['title'] ?? 'Untitled Task',
                                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                                  Text(
                                    "$appCount applicant(s) for this task",
                                    style: TextStyle(
                                      color: appCount > 0 ? primaryColor : Colors.grey[600],
                                      fontWeight: appCount > 0 ? FontWeight.bold : FontWeight.normal,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text("Posted: ${_formatDate(task['created_at'])} · Deadline: ${task['deadline']}", style: TextStyle(color: Colors.grey[500], fontSize: 11)),
                                      ElevatedButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(builder: (context) => ApplicantsPage(taskId: tId)),
                                          ).then((_) => _loadDashboardData());
                                        },
                                        icon: const Icon(Icons.people, size: 14, color: Colors.white),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: primaryColor,
                                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                        ),
                                        label: const Text(
                                          "Applicants",
                                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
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
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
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
}