import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'students_profile_page.dart';

class ApplicantsPage extends StatefulWidget {
  final String? taskId; // Optional: filter by specific task
  final int initialTab;
  const ApplicantsPage({super.key, this.taskId, this.initialTab = 0});

  @override
  State<ApplicantsPage> createState() => _ApplicantsPageState();
}

class _ApplicantsPageState extends State<ApplicantsPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _applicantsList = [];

  @override
  void initState() {
    super.initState();
    _loadApplicants();
  }

  Future<void> _loadApplicants() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      // 1. Fetch applications and tasks first
      var query = _supabase.from('applications').select('*, tasks(*)');

      if (widget.taskId != null) {
        query = query.eq('task_id', widget.taskId!);
      } else {
        // Fetch applications for all tasks posted by this teacher
        final teacherTasks = await _supabase.from('tasks').select('id').eq('teacher_id', user.id);
        final tIds = (teacherTasks as List).map((t) => t['id'].toString()).toList();
        if (tIds.isEmpty) {
          setState(() {
            _applicantsList = [];
            _isLoading = false;
          });
          return;
        }
        query = query.inFilter('task_id', tIds);
      }

      final appsRes = await query.order('created_at', ascending: false);
      final appsList = List<Map<String, dynamic>>.from(appsRes);

      if (appsList.isEmpty) {
        setState(() {
          _applicantsList = [];
          _isLoading = false;
        });
        return;
      }

      // 2. Fetch corresponding student details
      final studentIds = appsList.map((app) => app['student_id'].toString()).toSet().toList();
      final studentsRes = await _supabase.from('students').select('*').inFilter('id', studentIds);
      final studentsList = List<Map<String, dynamic>>.from(studentsRes);

      // Create a map of student_id -> student details
      final studentMap = {for (var s in studentsList) s['id'].toString(): s};

      // 3. Merge applications and students in Dart
      final mergedList = appsList.map((app) {
        final studentId = app['student_id'].toString();
        final student = studentMap[studentId];
        return {
          ...app,
          'students': student ?? {}, // Nest student details under 'students' key
        };
      }).toList();

      setState(() {
        _applicantsList = mergedList;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading applicants: $e')),
        );
      }
    }
  }

  Future<void> _acceptApplicant(Map<String, dynamic> app) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Accept Applicant', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to accept ${app['students']['name']} for this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Accept', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        // 1. Update application status and set rating to null
        await _supabase.from('applications').update({
          'status': 'Accepted',
          'rating': null,
        }).eq('id', app['id']);

        // 2. Insert notification for student
        final taskTitle = app['tasks']['title'] ?? 'your task';
        await _supabase.from('notifications').insert({
          'user_id': app['student_id'],
          'title': 'Application Accepted 🎉',
          'description': 'Your application for "$taskTitle" was accepted!',
          'type': 'success',
          'task_id': app['task_id'].toString(),
        });

        // 3. Log activity
        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Accepted applicant student ID ${app['student_id']} for task ID ${app['task_id']}',
        });

        _loadApplicants();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Applicant accepted successfully!'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to accept: $e')));
        }
      }
    }
  }

  Future<void> _rejectApplicant(Map<String, dynamic> app) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Decline Application', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to decline the application from ${app['students']['name']}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Decline', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        // 1. Update application status
        await _supabase.from('applications').update({
          'status': 'Rejected',
        }).eq('id', app['id']);

        // 2. Insert notification for student
        final taskTitle = app['tasks']['title'] ?? 'your task';
        await _supabase.from('notifications').insert({
          'user_id': app['student_id'],
          'title': 'Application Declined',
          'description': 'Your application for "$taskTitle" was declined.',
          'type': 'warning',
          'task_id': app['task_id'].toString(),
        });

        // 3. Log activity
        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Declined applicant student ID ${app['student_id']} for task ID ${app['task_id']}',
        });

        _loadApplicants();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Applicant declined.'), backgroundColor: Colors.red),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to decline: $e')));
        }
      }
    }
  }

  Future<void> _rateStudent(Map<String, dynamic> app) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    double selectedRating = 5.0;

    // Show rating picker dialog
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('Rate Student', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Assign a rating for ${app['students']['name']}:'),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starVal = index + 1.0;
                      return IconButton(
                        icon: Icon(
                          selectedRating >= starVal ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            selectedRating = starVal;
                          });
                        },
                      );
                    }),
                  ),
                  Text('${selectedRating.toStringAsFixed(1)} / 5.0', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 19, 103, 129)),
                  child: const Text('Submit', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      try {
        final studentId = app['student_id'].toString();

        // 1. Update application rating in Supabase
        await _supabase.from('applications').update({
          'rating': selectedRating,
        }).eq('id', app['id']);

        // 2. Fetch all student's accepted application ratings to calculate new average
        final ratingRes = await _supabase
            .from('applications')
            .select('rating')
            .eq('student_id', studentId)
            .eq('status', 'Accepted')
            .not('rating', 'is', null);

        double total = 0;
        final ratingsList = ratingRes as List;
        for (var r in ratingsList) {
          if (r['rating'] != null) {
            total += (r['rating'] as num).toDouble();
          }
        }
        double avgRating = ratingsList.isNotEmpty ? (total / ratingsList.length) : 5.0;

        // 3. Update students table (rating and reviews_count)
        await _supabase.from('students').update({
          'rating': avgRating,
          'reviews_count': ratingsList.length,
        }).eq('id', studentId);

        // 4. Send notification to student
        final taskTitle = app['tasks']['title'] ?? 'your task';
        await _supabase.from('notifications').insert({
          'user_id': studentId,
          'title': 'New Rating Received ⭐',
          'description': 'You received a rating of $selectedRating for "$taskTitle"!',
          'type': 'success',
          'task_id': app['task_id'].toString(),
        });

        // 5. Log activity
        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Rated student ID $studentId for task ID ${app['task_id']} with $selectedRating',
        });

        _loadApplicants();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Rating submitted successfully!'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to submit rating: $e')));
        }
      }
    }
  }

  void _showPreview(Map<String, dynamic> app) {
    final student = app['students'];
    final sSkills = List<String>.from(student['skills'] ?? []);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(student['name'] ?? 'Student Preview', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Department: ${student['department'] ?? 'N/A'}", style: GoogleFonts.poppins()),
              const SizedBox(height: 8),
              Text("Batch: ${student['batch'] ?? 'N/A'} | Sec: ${student['section'] ?? 'N/A'}", style: GoogleFonts.poppins()),
              const SizedBox(height: 8),
              Text("Semester: ${student['semester'] ?? 'N/A'}", style: GoogleFonts.poppins()),
              const SizedBox(height: 8),
              Text("Status: ${student['is_available'] == true ? 'Available' : 'Busy'}", style: GoogleFonts.poppins(color: student['is_available'] == true ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("Location: ${student['in_campus'] == true ? 'In Campus' : 'Out of Campus'}", style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Text("Skills: ${sSkills.isEmpty ? 'None' : sSkills.join(', ')}", style: GoogleFonts.poppins()),
              if ((student['bio'] ?? '').toString().isNotEmpty) ...[
                const Divider(height: 20),
                Text("Bio: ${student['bio']}", style: GoogleFonts.poppins(fontSize: 12, fontStyle: FontStyle.italic)),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  void _openFullProfile(Map<String, dynamic> app) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StudentProfilePage(
          student: app['students'],
          application: app,
        ),
      ),
    ).then((_) => _loadApplicants());
  }

  Widget _buildApplicantsList(List<Map<String, dynamic>> list, bool isAcceptedTab, BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (list.isEmpty) {
      return ListView(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
              child: Text(
                isAcceptedTab
                    ? "No accepted students found."
                    : "No student applications found for this task.",
                style: GoogleFonts.poppins(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final app = list[index];
        final student = app['students'];
        final task = app['tasks'];

        final String name = student['name'] ?? 'Student';
        final String dept = student['department'] ?? 'CS';
        final String taskTitle = task['title'] ?? 'Task';
        final String status = app['status'];

        final bool isPending = status == 'Pending';
        final bool isAvailable = student['is_available'] ?? true;
        final bool inCampus = student['in_campus'] ?? true;

        final List<String> skills = List<String>.from(student['skills'] ?? []).take(3).toList();

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 1.5,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 17)),
                        Text("Dept: $dept • Applied for: $taskTitle", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: status == 'Accepted'
                            ? Colors.green.withOpacity(0.12)
                            : (status == 'Rejected' ? Colors.red.withOpacity(0.12) : Colors.orange.withOpacity(0.12)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: GoogleFonts.poppins(
                          color: status == 'Accepted' ? Colors.green : (status == 'Rejected' ? Colors.red : Colors.orange),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Toggles & status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isAvailable ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isAvailable ? "Available" : "Busy",
                        style: TextStyle(color: isAvailable ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.school, size: 14, color: inCampus ? Colors.blue : Colors.orange),
                    const SizedBox(width: 4),
                    Text(inCampus ? "In Campus" : "Out of Campus", style: const TextStyle(fontSize: 11.5)),
                  ],
                ),
                const SizedBox(height: 12),

                // Skills preview chips
                if (skills.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    children: skills.map((s) => Chip(
                      label: Text(s, style: const TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                    )).toList(),
                  ),
                  const SizedBox(height: 12),
                ],

                // Action buttons based on tab
                if (isAcceptedTab) ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _openFullProfile(app),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: primaryColor),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text("Profile", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _rateStudent(app),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text("Rate", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Row 1 ACTIONS: Preview & Profile
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _showPreview(app),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: primaryColor),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: Text("Preview", style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _openFullProfile(app),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text("Profile", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),

                  // Row 2 ACTIONS: Accept & Decline (Only visible if Pending)
                  if (isPending) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _acceptApplicant(app),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text("Accept", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _rejectApplicant(app),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red[600],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text("Decline", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final acceptedList = _applicantsList.where((app) => app['status'] == 'Accepted').toList();

    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
        appBar: AppBar(
          title: Text(
            "Applicants Queue",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
          ),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: "All Applicants"),
              Tab(text: "Accepted Applicants"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            RefreshIndicator(
              onRefresh: _loadApplicants,
              child: _buildApplicantsList(_applicantsList, false, context),
            ),
            RefreshIndicator(
              onRefresh: _loadApplicants,
              child: _buildApplicantsList(acceptedList, true, context),
            ),
          ],
        ),
      ),
    );
  }
}