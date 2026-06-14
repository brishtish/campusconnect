import 'package:campus_connect/Teacher/t_home_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 't_task_details_page.dart'; // import details page
import '../deadline_checker.dart';

// Teacher Home Feed
// This is the first page a teacher lands on after logging in.
// It shows a welcome card, a summary of campus activity, and a big
// "Your Dashboard" button that goes to THomePage (the task management hub).

class TeacherHomeFeed extends StatefulWidget {
  const TeacherHomeFeed({super.key});

  @override
  State<TeacherHomeFeed> createState() => _TeacherHomeFeedState();
}

class _TeacherHomeFeedState extends State<TeacherHomeFeed> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _teacherData;
  List<Map<String, dynamic>> _recentTasks = [];
  int _totalStudents = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // Run background check for past deadlines
      await DeadlineChecker.checkAndTriggerNotifications(_supabase, user.id, true);

      // Load teacher profile
      final teacher = await _supabase
          .from('teachers')
          .select()
          .eq('id', user.id)
          .single();

      // Load recent tasks posted on campus (all teachers' tasks)
      final tasks = await _supabase
          .from('tasks')
          .select()
          .eq('status', 'Open')
          .order('created_at', ascending: false)
          .limit(5);

      // Load total available students count
      final students = await _supabase
          .from('students')
          .select('id')
          .eq('is_available', true);

      setState(() {
        _teacherData = teacher;
        _recentTasks = List<Map<String, dynamic>>.from(tasks);
        _totalStudents = (students as List).length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final name = _teacherData?['name'] ?? 'Teacher';
    final avatarUrl = _teacherData?['avatar'] ?? '';

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // --- Top App Bar (Collapsible) ---
          SliverAppBar(
            expandedHeight: 210,
            floating: false,
            pinned: true,
            backgroundColor: primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      primaryColor,
                      const Color.fromARGB(255, 10, 60, 80),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.white24,
                          backgroundImage: avatarUrl.startsWith('http') ? NetworkImage(avatarUrl) : null,
                          child: avatarUrl.startsWith('http')
                              ? null
                              : const Icon(Icons.person, size: 20, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hello, ${name.split(' ').first}! 👋',
                          style: GoogleFonts.concertOne(
                            fontSize: 26,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _teacherData?['designation'] ?? 'Faculty Member',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Dept: ${_teacherData?['department'] ?? '—'} | Room: ${_teacherData?['office_room'] ?? '—'}',
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- Campus Snapshot Card ---
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Campus Snapshot',
                            style: GoogleFonts.concertOne(
                              fontSize: 17,
                              color: primaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem(
                                Icons.task_alt,
                                '${_recentTasks.length}',
                                'Open Tasks',
                                Colors.green,
                              ),
                              _buildStatItem(
                                Icons.people_alt,
                                '$_totalStudents',
                                'Available Students',
                                Colors.blue,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- Big Dashboard Button ---
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const THomePage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.dashboard, color: Colors.white),
                    label: Text(
                      'Your Dashboard',
                      style: GoogleFonts.concertOne(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      minimumSize: const Size(double.infinity, 55),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // --- Recent Campus Activity ---
                  Text(
                    'Recent Campus Tasks',
                    style: GoogleFonts.concertOne(
                      fontSize: 17,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 10),

                  if (_recentTasks.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'No open tasks on campus yet.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _recentTasks.length,
                      itemBuilder: (context, index) {
                        final task = _recentTasks[index];
                        final isUrgent = task['is_urgent'] == true;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => TeacherTaskDetailsPage(task: task),
                                ),
                              ).then((_) => _loadData());
                            },
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: primaryColor,
                                child: Text(
                                  (task['teacher_avatar'] ?? 'T'),
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      task['title'] ?? 'Untitled',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (isUrgent)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.red[100],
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
                                ],
                              ),
                              subtitle: Text(
                                'By ${task['teacher_name'] ?? '—'} · Posted: ${_formatDate(task['created_at'])} · Due: ${task['deadline'] ?? '—'}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color, size: 26),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.grey),
          textAlign: TextAlign.center,
        ),
      ],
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
