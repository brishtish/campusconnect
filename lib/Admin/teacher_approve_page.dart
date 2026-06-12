import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Teacher Approve Page
// Lists all teachers whose profile 'is_approved' is false in the profiles table.
// Admin can tap Approve to set is_approved = true, or Reject to delete the account.

class TeacherApprovePage extends StatefulWidget {
  const TeacherApprovePage({super.key});

  @override
  State<TeacherApprovePage> createState() => _TeacherApprovePageState();
}

class _TeacherApprovePageState extends State<TeacherApprovePage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _pendingTeachers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPendingTeachers();
  }

  // Load all teachers with is_approved = false
  Future<void> _loadPendingTeachers() async {
    setState(() => _isLoading = true);
    try {
      // Get pending profile entries
      final profiles = await _supabase
          .from('profiles')
          .select('id, name, email')
          .eq('role', 'teacher')
          .eq('is_approved', false);

      // For each pending teacher, get their teacher-specific data too
      List<Map<String, dynamic>> combined = [];
      for (final profile in (profiles as List)) {
        try {
          final teacherData = await _supabase
              .from('teachers')
              .select('designation, department, office_room, created_at')
              .eq('id', profile['id'])
              .single();
          combined.add({...profile, ...teacherData});
        } catch (_) {
          // Teacher profile row might not exist yet if they just registered
          combined.add({...profile});
        }
      }

      setState(() {
        _pendingTeachers = combined;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  // Approve a teacher
  Future<void> _approveTeacher(String teacherId, String teacherName) async {
    try {
      await _supabase
          .from('profiles')
          .update({'is_approved': true})
          .eq('id', teacherId);

      // Log the action
      final adminUser = _supabase.auth.currentUser;
      await _supabase.from('activity_logs').insert({
        'user_id': adminUser?.id ?? teacherId,
        'email': adminUser?.email ?? 'admin',
        'action': 'Admin approved teacher: $teacherName',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$teacherName has been approved.'),
            backgroundColor: Colors.green,
          ),
        );
      }
      _loadPendingTeachers(); // Refresh the list
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error approving teacher: $e')),
        );
      }
    }
  }

  // Reject/delete a teacher account
  Future<void> _rejectTeacher(String teacherId, String teacherName) async {
    // Show confirmation dialog first
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Teacher'),
        content: Text(
          'This will permanently delete $teacherName\'s account. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // Delete from teachers table (cascade will handle related data)
      await _supabase.from('teachers').delete().eq('id', teacherId);
      // Delete from profiles table
      await _supabase.from('profiles').delete().eq('id', teacherId);

      // Log the action
      final adminUser = _supabase.auth.currentUser;
      await _supabase.from('activity_logs').insert({
        'user_id': adminUser?.id ?? teacherId,
        'email': adminUser?.email ?? 'admin',
        'action': 'Admin rejected and deleted teacher: $teacherName',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$teacherName\'s account was rejected and removed.'),
            backgroundColor: Colors.red,
          ),
        );
      }
      _loadPendingTeachers(); // Refresh
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error rejecting teacher: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Approve Teachers',
          style: GoogleFonts.concertOne(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadPendingTeachers,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pendingTeachers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline, size: 60, color: Colors.green[300]),
                      const SizedBox(height: 12),
                      Text(
                        'No pending approvals!',
                        style: GoogleFonts.concertOne(fontSize: 18, color: Colors.grey),
                      ),
                      const Text(
                        'All teacher accounts are approved.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPendingTeachers,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pendingTeachers.length,
                    itemBuilder: (context, index) {
                      final teacher = _pendingTeachers[index];
                      final name = teacher['name'] ?? 'Unknown';
                      final email = teacher['email'] ?? '';
                      final designation = teacher['designation'] ?? 'N/A';
                      final department = teacher['department'] ?? 'N/A';
                      final room = teacher['office_room'] ?? 'N/A';
                      final id = teacher['id'];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22,
                                    backgroundColor: primaryColor.withOpacity(0.1),
                                    child: Text(
                                      name.isNotEmpty ? name[0].toUpperCase() : 'T',
                                      style: TextStyle(
                                        color: primaryColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        Text(
                                          email,
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.orange[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'PENDING',
                                      style: TextStyle(
                                        color: Colors.orange,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Divider(height: 1),
                              const SizedBox(height: 10),
                              _buildInfoRow(Icons.work_outline, 'Designation', designation),
                              const SizedBox(height: 4),
                              _buildInfoRow(Icons.account_balance_outlined, 'Department', department),
                              const SizedBox(height: 4),
                              _buildInfoRow(Icons.meeting_room_outlined, 'Office Room', room),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _rejectTeacher(id, name),
                                      icon: const Icon(Icons.close, size: 16, color: Colors.red),
                                      label: const Text('Reject', style: TextStyle(color: Colors.red)),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: Colors.red),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _approveTeacher(id, name),
                                      icon: const Icon(Icons.check, size: 16, color: Colors.white),
                                      label: const Text('Approve', style: TextStyle(color: Colors.white)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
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

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: Colors.grey),
        const SizedBox(width: 6),
        Text('$label: ', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
