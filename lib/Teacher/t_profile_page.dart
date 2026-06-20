import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io' as io; // import for io.File
import 't_settings.dart';
import 't_task_details_page.dart';

class TProfilePage extends StatefulWidget {
  const TProfilePage({super.key});

  @override
  State<TProfilePage> createState() => _TProfilePageState();
}

class _TProfilePageState extends State<TProfilePage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  bool _isUploading = false;
  String _uploadStatus = '';

  Map<String, dynamic>? _teacherData;
  List<Map<String, dynamic>> _myRecentTasks = [];
  int _totalTasks = 0;
  int _activeTasks = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // 1. Fetch teacher details
      final teacher = await _supabase
          .from('teachers')
          .select()
          .eq('id', user.id)
          .single();

      // 2. Fetch tasks stats
      final tasks = await _supabase
          .from('tasks')
          .select()
          .eq('teacher_id', user.id);

      final tasksList = List<Map<String, dynamic>>.from(tasks);
      final active = tasksList.where((t) => t['status'] == 'Open').length;

      // 3. Fetch 3 recent tasks
      final recentTasks = await _supabase
          .from('tasks')
          .select()
          .eq('teacher_id', user.id)
          .order('created_at', ascending: false)
          .limit(3);

      setState(() {
        _teacherData = teacher;
        _totalTasks = tasksList.length;
        _activeTasks = active;
        _myRecentTasks = List<Map<String, dynamic>>.from(recentTasks);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: $e')),
        );
      }
    }
  }

  Future<void> _uploadFileWithFallback(String filePath, PlatformFile file, {required bool isBinary}) async {
    try {
      if (isBinary) {
        await _supabase.storage.from('profiles').uploadBinary(filePath, file.bytes!);
      } else {
        final ioFile = io.File(file.path!);
        await _supabase.storage.from('profiles').upload(filePath, ioFile);
      }
    } on StorageException catch (se) {
      if (se.message.contains('Bucket not found') || se.statusCode == '404' || se.message.contains('not found')) {
        try {
          await _supabase.storage.createBucket('profiles', const BucketOptions(public: true));
          if (isBinary) {
            await _supabase.storage.from('profiles').uploadBinary(filePath, file.bytes!);
          } else {
            final ioFile = io.File(file.path!);
            await _supabase.storage.from('profiles').upload(filePath, ioFile);
          }
        } catch (_) {
          rethrow;
        }
      } else {
        rethrow;
      }
    }
  }

  Future<void> _pickAndUploadImage() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      withData: true,
    );

    if (!mounted) return;
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    final ext = file.extension?.toLowerCase();

    if (ext != 'jpg' && ext != 'jpeg' && ext != 'png') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only JPG, JPEG, and PNG files are allowed!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadStatus = 'Uploading profile picture...';
    });

    try {
      final fileName = 'avatar_t_${user.id}_${DateTime.now().millisecondsSinceEpoch}.$ext';
      final filePath = 'avatars/$fileName';

      final isBinary = kIsWeb;
      await _uploadFileWithFallback(filePath, file, isBinary: isBinary);

      final publicUrl = _supabase.storage.from('profiles').getPublicUrl(filePath);

      // Update teachers table
      await _supabase.from('teachers').update({'avatar': publicUrl}).eq('id', user.id);

      // Log action
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Uploaded teacher profile picture',
      });

      _loadProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e. Make sure a public bucket named "profiles" exists in Supabase Storage.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _showEditProfileDialog() {
    final user = _supabase.auth.currentUser;
    if (user == null || _teacherData == null) return;

    final userEmail = user.email ?? 'teacher@university.edu';
    final nameController = TextEditingController(text: _teacherData!['name']);
    final designationController = TextEditingController(text: _teacherData!['designation']);
    final deptController = TextEditingController(text: _teacherData!['department']);
    final officeRoomController = TextEditingController(text: _teacherData!['office_room']);
    final emailController = TextEditingController(text: _teacherData!['contact_email'] ?? userEmail);
    final phoneController = TextEditingController(text: _teacherData!['contact_number'] ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Edit Profile Info', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full Name')),
              const SizedBox(height: 8),
              TextField(controller: designationController, decoration: const InputDecoration(labelText: 'Designation')),
              const SizedBox(height: 8),
              TextField(controller: deptController, decoration: const InputDecoration(labelText: 'Department')),
              const SizedBox(height: 8),
              TextField(controller: officeRoomController, decoration: const InputDecoration(labelText: 'Office Room')),
              const SizedBox(height: 8),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Contact Email'), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 8),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Contact Number'), keyboardType: TextInputType.phone),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final newName = nameController.text.trim();
                final newDesig = designationController.text.trim();
                final newDept = deptController.text.trim();
                final newRoom = officeRoomController.text.trim();
                final newEmail = emailController.text.trim();
                final newPhone = phoneController.text.trim();

                if (newName.isEmpty) return;

                Navigator.pop(context);
                setState(() => _isLoading = true);

                try {
                  // Update profiles table
                  await _supabase.from('profiles').update({'name': newName}).eq('id', user.id);

                  // Update teachers table with fallback for missing Supabase columns
                  try {
                    await _supabase.from('teachers').update({
                      'name': newName,
                      'designation': newDesig,
                      'department': newDept,
                      'office_room': newRoom,
                      'contact_email': newEmail,
                      'contact_number': newPhone,
                    }).eq('id', user.id);
                  } catch (supabaseError) {
                    // Fallback to update without contact fields
                    await _supabase.from('teachers').update({
                      'name': newName,
                      'designation': newDesig,
                      'department': newDept,
                      'office_room': newRoom,
                    }).eq('id', user.id);

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Contact details not saved. Please run SQL migration in Supabase.'),
                          backgroundColor: Colors.orange,
                          duration: Duration(seconds: 6),
                        ),
                      );
                    }
                  }

                  // Log activity
                  await _supabase.from('activity_logs').insert({
                    'user_id': user.id,
                    'email': user.email,
                    'action': 'Updated teacher profile details',
                  });

                  _loadProfile();
                } catch (e) {
                  setState(() => _isLoading = false);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 19, 103, 129)),
              child: const Text('Save Changes', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final userEmail = _supabase.auth.currentUser?.email ?? 'teacher@university.edu';

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final String name = _teacherData?['name'] ?? 'Faculty';
    final String designation = _teacherData?['designation'] ?? 'Professor';
    final String department = _teacherData?['department'] ?? 'CS';
    final String officeRoom = _teacherData?['office_room'] ?? '';
    final String avatarUrl = _teacherData?['avatar'] ?? '';
    final String contactEmail = _teacherData?['contact_email'] ?? userEmail;
    final String contactNumber = _teacherData?['contact_number'] ?? '';

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          "Profile Details",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TSettings()),
              ).then((_) => _loadProfile());
            },
            icon: const Icon(Icons.settings),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Collapsible-like Header Container
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 25, bottom: 25),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white24,
                        backgroundImage: avatarUrl.startsWith('http') ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl.startsWith('http')
                            ? null
                            : const Icon(Icons.person, size: 55, color: Colors.white),
                      ),
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          iconSize: 16,
                          onPressed: _pickAndUploadImage,
                          icon: Icon(Icons.edit, color: primaryColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    userEmail,
                    style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 15),

                  // Dashboard Metrics inside profile
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildMetricItem("$_totalTasks", "Posted"),
                      _buildMetricItem("$_activeTasks", "Active"),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            if (_isUploading) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Card(
                  color: primaryColor.withOpacity(0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const CircularProgressIndicator(strokeWidth: 2),
                        const SizedBox(width: 15),
                        Text(_uploadStatus, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Section 1: Teacher Information
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Faculty Details",
                            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
                          ),
                          IconButton(
                            icon: Icon(Icons.edit, color: primaryColor, size: 20),
                            onPressed: _showEditProfileDialog,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildInfoRow("Designation", designation),
                      const Divider(height: 20),
                      _buildInfoRow("Department", department),
                      const Divider(height: 20),
                      _buildInfoRow("Office Room", officeRoom.isNotEmpty ? officeRoom : "N/A"),
                      const Divider(height: 20),
                      _buildInfoRow("Contact Email", contactEmail),
                      const Divider(height: 20),
                      _buildInfoRow("Contact Number", contactNumber.isNotEmpty ? contactNumber : "Not provided"),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Section 2: Recent Posted Tasks
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Recent Opportunities",
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
                      ),
                      const SizedBox(height: 10),
                      _myRecentTasks.isEmpty
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(child: Text("No tasks posted recently.", style: TextStyle(color: Colors.grey[500]))),
                            )
                          : Column(
                              children: _myRecentTasks.map((task) {
                                final isOpen = task['status'] == 'Open';
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => TeacherTaskDetailsPage(task: task),
                                      ),
                                    ).then((_) => _loadProfile());
                                  },
                                  leading: CircleAvatar(
                                    backgroundColor: primaryColor.withOpacity(0.08),
                                    child: Icon(Icons.task, color: primaryColor),
                                  ),
                                  title: Text(task['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  subtitle: Text("Deadline: ${task['deadline']}", style: const TextStyle(fontSize: 12)),
                                  trailing: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isOpen ? Colors.green.withOpacity(0.12) : Colors.red.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      task['status'] ?? 'Open',
                                      style: TextStyle(color: isOpen ? Colors.green : Colors.red, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String val, String label) {
    return Column(
      children: [
        Text(val, style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }
}