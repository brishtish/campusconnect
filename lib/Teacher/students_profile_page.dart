import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // import for Clipboard
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StudentProfilePage extends StatefulWidget {
  final Map<String, dynamic> student;
  final Map<String, dynamic>? application; // Optional application details

  const StudentProfilePage({super.key, required this.student, this.application});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  double _avgRating = 5.0;
  int _reviewsCount = 0;
  List<String> _completedTasks = [];
  String? _appStatus;

  @override
  void initState() {
    super.initState();
    _appStatus = widget.application?['status'];
    _loadStudentDetails();
  }

  Future<void> _loadStudentDetails() async {
    try {
      final studentId = widget.student['id'].toString();

      // 1. Calculate dynamic average rating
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

      // 2. Fetch completed tasks history (accepted applications)
      final completedTasksRes = await _supabase
          .from('applications')
          .select('tasks(title)')
          .eq('student_id', studentId)
          .eq('status', 'Accepted');

      final completed = <String>[];
      for (var app in completedTasksRes as List) {
        if (app['tasks'] != null && app['tasks']['title'] != null) {
          completed.add(app['tasks']['title']);
        }
      }

      setState(() {
        _reviewsCount = ratingsList.length;
        _avgRating = ratingsList.isNotEmpty ? (total / ratingsList.length) : 5.0;
        _completedTasks = completed;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading student profile: $e')),
        );
      }
    }
  }

  Future<void> _acceptStudent() async {
    if (widget.application == null) return;
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    double selectedRating = 5.0;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Text('Accept & Rate Student', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Assign a task completion rating for ${widget.student['name']}:'),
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
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  child: const Text('Accept', style: TextStyle(color: Colors.white)),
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
        await _supabase.from('applications').update({
          'status': 'Accepted',
          'rating': selectedRating,
        }).eq('id', widget.application!['id']);

        final taskTitle = widget.application!['tasks']?['title'] ?? 'your task';
        await _supabase.from('notifications').insert({
          'user_id': widget.student['id'],
          'title': 'Application Accepted 🎉',
          'description': 'Your application for "$taskTitle" was accepted! Rating: $selectedRating',
          'type': 'success',
          'task_id': widget.application!['task_id'].toString(),
        });

        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Accepted student ${widget.student['name']} on profile view with rating $selectedRating',
        });

        setState(() {
          _appStatus = 'Accepted';
        });
        _loadStudentDetails();
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to accept: $e')));
        }
      }
    }
  }

  Future<void> _rejectStudent() async {
    if (widget.application == null) return;
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Decline Application'),
        content: Text('Decline application from ${widget.student['name']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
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
        await _supabase.from('applications').update({
          'status': 'Rejected',
        }).eq('id', widget.application!['id']);

        final taskTitle = widget.application!['tasks']?['title'] ?? 'your task';
        await _supabase.from('notifications').insert({
          'user_id': widget.student['id'],
          'title': 'Application Declined',
          'description': 'Your application for "$taskTitle" was declined.',
          'type': 'warning',
          'task_id': widget.application!['task_id'].toString(),
        });

        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Declined student ${widget.student['name']} on profile view',
        });

        setState(() {
          _appStatus = 'Rejected';
        });
        _loadStudentDetails();
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to decline: $e')));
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

    final String name = widget.student['name'] ?? 'Student';
    final String dept = widget.student['department'] ?? '';
    final String batch = widget.student['batch'] ?? '';
    final String section = widget.student['section'] ?? '';
    final String semester = widget.student['semester'] ?? '';
    final String bio = widget.student['bio'] ?? '';
    final String avatarUrl = widget.student['avatar'] ?? '';
    final String cvUrl = widget.student['cv_url'] ?? '';
    final List<String> skills = List<String>.from(widget.student['skills'] ?? []);
    final bool isAvailable = widget.student['is_available'] ?? true;
    final bool inCampus = widget.student['in_campus'] ?? true;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          "Student Profile",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: primaryColor,
                      backgroundImage: avatarUrl.startsWith('http') ? NetworkImage(avatarUrl) : null,
                      child: avatarUrl.startsWith('http')
                          ? null
                          : const Icon(Icons.person, size: 50, color: Colors.white),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      name,
                      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      dept.isNotEmpty ? dept : "Department not specified",
                      style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
                    ),
                    if (batch.isNotEmpty)
                      Text(
                        "Batch: $batch | Sec: $section | Sem: $semester",
                        style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 12),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Bio Card
            if (bio.isNotEmpty) ...[
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Bio", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 8),
                      Text(bio, style: GoogleFonts.poppins(fontSize: 13.5, color: isDark ? Colors.grey[300] : Colors.grey[700])),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],

            // Availability status
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.circle, color: isAvailable ? Colors.green : Colors.red, size: 14),
                        const SizedBox(width: 8),
                        Text(
                          isAvailable ? "Available for Tasks" : "Busy / Not Available",
                          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Icon(Icons.school, color: inCampus ? Colors.blue : Colors.orange, size: 18),
                        const SizedBox(width: 5),
                        Text(inCampus ? "In Campus" : "Out of Campus", style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Rating Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Average Rating", style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 20),
                            Text(" ${_avgRating.toStringAsFixed(1)} / 5.0", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                    Text("$_reviewsCount task(s) completed", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Skills Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Skills Cloud", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 12),
                    skills.isEmpty
                        ? const Text("No skills specified.", style: TextStyle(color: Colors.grey))
                        : Wrap(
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
            const SizedBox(height: 15),

            // CV Card
            if (cvUrl.isNotEmpty) ...[
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Curriculum Vitae (CV)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                // Copy link
                                Clipboard.setData(ClipboardData(text: cvUrl));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('CV URL copied to clipboard!')),
                                );
                              },
                              icon: const Icon(Icons.link),
                              label: const Text("Copy CV Link"),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
            ],

            // Completed Tasks Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Completed Tasks", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 10),
                    _completedTasks.isEmpty
                        ? Text("No tasks completed yet.", style: TextStyle(color: Colors.grey[500], fontSize: 12))
                        : Column(
                            children: _completedTasks.map((t) => ListTile(
                              leading: const Icon(Icons.check_circle, color: Colors.green, size: 20),
                              title: Text(t, style: const TextStyle(fontSize: 13.5)),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            )).toList(),
                          ),
                  ],
                ),
              ),
            ),

            // Accept / Reject Buttons (Visible if application is pending)
            if (_appStatus == 'Pending') ...[
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _acceptStudent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text("Accept Student", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _rejectStudent,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text("Decline", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}