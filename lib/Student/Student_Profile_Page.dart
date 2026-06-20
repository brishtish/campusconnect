import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io' as io;
import 'student_settings_page.dart';

class StudentProfilePage extends StatefulWidget {
  const StudentProfilePage({super.key});

  @override
  State<StudentProfilePage> createState() => _StudentProfilePageState();
}

class _StudentProfilePageState extends State<StudentProfilePage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  bool _isUploading = false;
  String _uploadStatus = '';

  Map<String, dynamic>? _studentData;
  double _avgRating = 5.0;
  int _reviewsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      // 1. Fetch student specific details
      final student = await _supabase
          .from('students')
          .select()
          .eq('id', user.id)
          .single();

      // 2. Calculate average rating
      final ratingRes = await _supabase
          .from('applications')
          .select('rating')
          .eq('student_id', user.id)
          .eq('status', 'Accepted')
          .not('rating', 'is', null);

      double total = 0;
      final ratingsList = ratingRes as List;
      for (var r in ratingsList) {
        if (r['rating'] != null) {
          total += (r['rating'] as num).toDouble();
        }
      }

      setState(() {
        _studentData = student;
        _reviewsCount = ratingsList.length;
        _avgRating = ratingsList.isNotEmpty ? (total / ratingsList.length) : 5.0;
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

    // Pick JPEG or PNG
    final FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      withData: true,
    );

    if (!mounted) return;
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;

    // Validate extension
    final ext = file.extension?.toLowerCase();
    if (ext != 'jpg' && ext != 'jpeg' && ext != 'png') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only JPG, JPEG, and PNG files are allowed for profile pictures!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadStatus = 'Uploading profile picture...';
    });

    try {
      final fileName = 'avatar_${user.id}_${DateTime.now().millisecondsSinceEpoch}.$ext';
      final filePath = 'avatars/$fileName';

      final isBinary = kIsWeb;
      await _uploadFileWithFallback(filePath, file, isBinary: isBinary);

      final publicUrl = _supabase.storage.from('profiles').getPublicUrl(filePath);

      // Update student table
      await _supabase.from('students').update({'avatar': publicUrl}).eq('id', user.id);

      // Log action
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Uploaded profile picture to storage',
      });

      _loadProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture updated successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e. Ensure a public bucket named "profiles" exists in Supabase Storage.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _pickAndUploadCV() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    // Pick PDF, PNG, JPEG
    final FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
      withData: true,
    );

    if (!mounted) return;
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;

    // Validate extension
    final ext = file.extension?.toLowerCase();
    if (ext != 'pdf' && ext != 'png' && ext != 'jpg' && ext != 'jpeg') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only PDF, PNG, JPG, and JPEG files are allowed for CVs!'), backgroundColor: Colors.red),
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadStatus = 'Uploading CV document...';
    });

    try {
      final fileName = 'cv_${user.id}_${DateTime.now().millisecondsSinceEpoch}.$ext';
      final filePath = 'cvs/$fileName';

      final isBinary = kIsWeb;
      await _uploadFileWithFallback(filePath, file, isBinary: isBinary);

      final publicUrl = _supabase.storage.from('profiles').getPublicUrl(filePath);

      // Update student table
      await _supabase.from('students').update({'cv_url': publicUrl}).eq('id', user.id);

      // Log action
      await _supabase.from('activity_logs').insert({
        'user_id': user.id,
        'email': user.email,
        'action': 'Uploaded CV to storage',
      });

      _loadProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CV uploaded successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e. Ensure a public bucket named "profiles" exists in Supabase Storage.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _showEditProfileDialog() {
    final user = _supabase.auth.currentUser;
    if (user == null || _studentData == null) return;

    final nameController = TextEditingController(text: _studentData!['name']);
    final studentIdController = TextEditingController(text: _studentData!['student_id']);
    final batchController = TextEditingController(text: _studentData!['batch']);
    final deptController = TextEditingController(text: _studentData!['department']);
    final sectionController = TextEditingController(text: _studentData!['section']);
    final semesterController = TextEditingController(text: _studentData!['semester']);
    final bioController = TextEditingController(text: _studentData!['bio']);
    final skillsController = TextEditingController(text: List<String>.from(_studentData!['skills'] ?? []).join(', '));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          scrollable: true,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Edit Profile Details', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full Name')),
              const SizedBox(height: 8),
              TextField(controller: studentIdController, decoration: const InputDecoration(labelText: 'Student ID')),
              const SizedBox(height: 8),
              TextField(controller: batchController, decoration: const InputDecoration(labelText: 'Batch')),
              const SizedBox(height: 8),
              TextField(controller: deptController, decoration: const InputDecoration(labelText: 'Department')),
              const SizedBox(height: 8),
              TextField(controller: sectionController, decoration: const InputDecoration(labelText: 'Section')),
              const SizedBox(height: 8),
              TextField(controller: semesterController, decoration: const InputDecoration(labelText: 'Semester')),
              const SizedBox(height: 8),
              TextField(controller: skillsController, decoration: const InputDecoration(labelText: 'Skills (comma-separated)', hintText: 'Python, Flutter, ML')),
              const SizedBox(height: 8),
              TextField(controller: bioController, maxLines: 2, decoration: const InputDecoration(labelText: 'Short Bio')),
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
                final newId = studentIdController.text.trim();
                final newBatch = batchController.text.trim();
                final newDept = deptController.text.trim();
                final newSect = sectionController.text.trim();
                final newSem = semesterController.text.trim();
                final newBio = bioController.text.trim();
                final newSkills = skillsController.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

                if (newName.isEmpty) return;

                Navigator.pop(context);
                setState(() => _isLoading = true);

                try {
                  // Update profiles table
                  await _supabase.from('profiles').update({'name': newName}).eq('id', user.id);

                  // Update students table
                  await _supabase.from('students').update({
                    'name': newName,
                    'student_id': newId,
                    'batch': newBatch,
                    'department': newDept,
                    'section': newSect,
                    'semester': newSem,
                    'bio': newBio,
                    'skills': newSkills,
                  }).eq('id', user.id);

                  // Log activity
                  await _supabase.from('activity_logs').insert({
                    'user_id': user.id,
                    'email': user.email,
                    'action': 'Updated student profile info',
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
              child: const Text('Save Details', style: TextStyle(color: Colors.white)),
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

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final String name = _studentData?['name'] ?? 'Name';
    final String studentId = _studentData?['student_id'] ?? '';
    final String batch = _studentData?['batch'] ?? '';
    final String department = _studentData?['department'] ?? '';
    final String section = _studentData?['section'] ?? '';
    final String semester = _studentData?['semester'] ?? '';
    final String bio = _studentData?['bio'] ?? '';
    final String avatarUrl = _studentData?['avatar'] ?? '';
    final String cvUrl = _studentData?['cv_url'] ?? '';
    final List<String> skills = List<String>.from(_studentData?['skills'] ?? []);

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color.fromRGBO(245, 247, 251, 1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "My Profile",
          style: GoogleFonts.poppins(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: isDark ? Colors.white : Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StudentSettingsPage(),
                ),
              ).then((_) => _loadProfile());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (_isUploading) ...[
              Card(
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
              const SizedBox(height: 10),
            ],

            // Profile Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 50,
                          backgroundColor: primaryColor,
                          backgroundImage: avatarUrl.startsWith('http') ? NetworkImage(avatarUrl) : null,
                          child: avatarUrl.startsWith('http')
                              ? null
                              : const Icon(Icons.person, size: 55, color: Colors.white),
                        ),
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: primaryColor,
                          child: IconButton(
                            iconSize: 16,
                            onPressed: _pickAndUploadImage,
                            icon: const Icon(Icons.camera_alt, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      department.isNotEmpty ? department : "Department not specified",
                      style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
                    ),
                    if (studentId.isNotEmpty)
                      Text(
                        "ID: $studentId | Batch: $batch | Sec: $section",
                        style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 12),
                      ),
                    if (semester.isNotEmpty)
                      Text(
                        "Semester: $semester",
                        style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 12),
                      ),
                    const Divider(height: 25),
                    ElevatedButton.icon(
                      onPressed: _showEditProfileDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                      label: const Text(
                        "Edit Details",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Rating Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Student Rating",
                          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 20),
                            const SizedBox(width: 6),
                            Text(
                              "${_avgRating.toStringAsFixed(1)} / 5.0",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      "$_reviewsCount tasks completed",
                      style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Skills Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Skills Cloud",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    skills.isEmpty
                        ? Text("Add skills in the profile edit details popup.", style: TextStyle(color: Colors.grey[500], fontSize: 12))
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: skills.map((skill) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  skill,
                                  style: TextStyle(
                                    color: primaryColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),

            // CV Upload Card
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Curriculum Vitae (CV)",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Upload your latest CV in PDF, PNG, or JPG format. Teachers will view this when you apply.",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(                          child: ElevatedButton.icon(
                            onPressed: _pickAndUploadCV,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
                              foregroundColor: isDark ? Colors.white70 : Colors.black87,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.upload_file),
                            label: const Text("Upload CV"),
                          ),
                        ),
                        if (cvUrl.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: cvUrl));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('CV URL copied to clipboard!')),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.link),
                              label: const Text("Copy Link"),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (cvUrl.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        "Uploaded CV Link: $cvUrl",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: primaryColor, fontSize: 11, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            if (bio.isNotEmpty) ...[
              const SizedBox(height: 15),
              // Bio Card
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Short Bio",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        bio,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey[800],
                          height: 1.5,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
