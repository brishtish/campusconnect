import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateTaskPage extends StatefulWidget {
  final Map<String, dynamic>? task; // Optional task to edit
  const CreateTaskPage({super.key, this.task});

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = false;

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isUrgent = false;
  String _selectedReminder = '1h';

  final List<String> _defaultSkills = [
    "Flutter",
    "Python",
    "AI",
    "Machine Learning",
    "Networking",
    "UI/UX",
  ];
  List<String> _skillsList = [];
  List<String> _selectedSkills = [];

  final List<String> _reminders = ['10m', '15m', '30m', '1h', 'none'];

  @override
  void initState() {
    super.initState();
    _skillsList = List<String>.from(_defaultSkills);

    if (widget.task != null) {
      _titleController.text = widget.task!['title'] ?? '';
      _descriptionController.text = widget.task!['description'] ?? '';
      _isUrgent = widget.task!['is_urgent'] ?? false;
      _selectedReminder = widget.task!['reminder_interval'] ?? '1h';
      _selectedSkills = List<String>.from(widget.task!['required_skills'] ?? []);

      // Add task skills to list if not present
      for (var skill in _selectedSkills) {
        if (!_skillsList.contains(skill)) {
          _skillsList.add(skill);
        }
      }

      // Handle deadline parsing
      final String deadlineStr = widget.task!['deadline'] ?? '';
      if (deadlineStr.isNotEmpty) {
        try {
          String datePart = deadlineStr;
          String? timePart;
          if (deadlineStr.contains(' at ')) {
            final parts = deadlineStr.split(' at ');
            datePart = parts[0];
            timePart = parts[1];
          }

          final dateParts = datePart.split(' ');
          if (dateParts.length == 3) {
            final day = int.tryParse(dateParts[0]);
            final monthName = dateParts[1];
            final year = int.tryParse(dateParts[2]);
            final month = _getMonthNumberFromName(monthName);
            if (day != null && month != null && year != null) {
              _selectedDate = DateTime(year, month, day);
            }
          }

          if (timePart != null) {
            final timeParts = timePart.split(' ');
            if (timeParts.length == 2) {
              final timeStr = timeParts[0];
              final ampm = timeParts[1];
              final hm = timeStr.split(':');
              if (hm.length == 2) {
                int? hour = int.tryParse(hm[0]);
                final minute = int.tryParse(hm[1]);
                if (hour != null && minute != null) {
                  if (ampm.toUpperCase() == 'PM' && hour < 12) {
                    hour += 12;
                  } else if (ampm.toUpperCase() == 'AM' && hour == 12) {
                    hour = 0;
                  }
                  _selectedTime = TimeOfDay(hour: hour, minute: minute);
                }
              }
            }
          }
        } catch (_) {}
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 7)),
    );

    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _pickTime() async {
    TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );

    if (pickedTime != null) {
      setState(() {
        _selectedTime = pickedTime;
      });
    }
  }

  void _clearTime() {
    setState(() {
      _selectedTime = null;
    });
  }

  void _showAddCustomSkillDialog() {
    final customSkillController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text("Add Custom Skill", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          content: TextField(
            controller: customSkillController,
            decoration: const InputDecoration(hintText: "e.g. Cisco Packet Tracer, Java FX"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final skill = customSkillController.text.trim();
                if (skill.isNotEmpty) {
                  setState(() {
                    if (!_skillsList.contains(skill)) {
                      _skillsList.add(skill);
                    }
                    if (!_selectedSkills.contains(skill)) {
                      _selectedSkills.add(skill);
                    }
                  });
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 19, 103, 129)),
              child: const Text("Add", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitTask() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final title = _titleController.text.trim();
    final desc = _descriptionController.text.trim();

    if (title.isEmpty || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Title and description are required!")),
      );
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select an application deadline!")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final dateStr = "${_selectedDate!.day} ${_getMonthName(_selectedDate!.month)} ${_selectedDate!.year}";
      final timeStr = _selectedTime != null ? " at ${_selectedTime!.format(context)}" : "";
      final formattedDeadline = "$dateStr$timeStr";

      // 1. Get teacher profile details
      final profile = await _supabase
          .from('profiles')
          .select('name')
          .eq('id', user.id)
          .single();

      final teacherName = profile['name'] ?? 'Faculty Member';

      if (widget.task != null) {
        // Edit flow
        await _supabase.from('tasks').update({
          'title': title,
          'description': desc,
          'required_skills': _selectedSkills,
          'deadline': formattedDeadline,
          'is_urgent': _isUrgent,
          'reminder_interval': _selectedReminder,
        }).eq('id', widget.task!['id']);

        // Log edit
        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Edited task: $title',
        });
      } else {
        // Create flow
        await _supabase.from('tasks').insert({
          'title': title,
          'description': desc,
          'teacher_id': user.id,
          'teacher_name': teacherName,
          'required_skills': _selectedSkills,
          'deadline': formattedDeadline,
          'status': 'Open',
          'is_urgent': _isUrgent,
          'reminder_interval': _selectedReminder,
        });

        // Log post
        await _supabase.from('activity_logs').insert({
          'user_id': user.id,
          'email': user.email,
          'action': 'Posted new task: $title',
        });
      }

      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.task != null ? "Task updated successfully!" : "Task posted successfully!"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Returns true to trigger refresh
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to post task: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  int? _getMonthNumberFromName(String name) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final idx = months.indexWhere((m) => name.toLowerCase().startsWith(m.toLowerCase()));
    return idx != -1 ? idx + 1 : null;
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          widget.task != null ? "Edit Task" : "Create Task",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TITLE
                      Text("Task Title", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: primaryColor)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          hintText: "Enter task title",
                          filled: true,
                          fillColor: isDark ? Colors.grey[850] : Colors.grey[100],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // DESCRIPTION
                      Text("Description", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: primaryColor)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _descriptionController,
                        maxLines: 4,
                        decoration: InputDecoration(
                          hintText: "Provide details of the research or job tasks...",
                          filled: true,
                          fillColor: isDark ? Colors.grey[850] : Colors.grey[100],
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // URGENCY & REMINDERS ROW
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Urgency", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: primaryColor)),
                                Row(
                                  children: [
                                    const Text("Mark as Urgent"),
                                    Checkbox(
                                      value: _isUrgent,
                                      activeColor: Colors.red,
                                      onChanged: (val) {
                                        setState(() => _isUrgent = val ?? false);
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Reminders", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: primaryColor)),
                                DropdownButton<String>(
                                  value: _selectedReminder,
                                  isExpanded: true,
                                  items: _reminders.map((val) {
                                    return DropdownMenuItem(value: val, child: Text(val == 'none' ? 'No reminders' : 'Every $val'));
                                  }).toList(),
                                  onChanged: (val) {
                                    setState(() => _selectedReminder = val ?? '1h');
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // REQUIRED SKILLS
                      Text("Required Skills", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: primaryColor)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ..._skillsList.map((skill) {
                            bool isSelected = _selectedSkills.contains(skill);
                            return FilterChip(
                              label: Text(skill),
                              selected: isSelected,
                              selectedColor: primaryColor.withOpacity(0.25),
                              checkmarkColor: primaryColor,
                              onSelected: (selected) {
                                setState(() {
                                  if (selected) {
                                    _selectedSkills.add(skill);
                                  } else {
                                    _selectedSkills.remove(skill);
                                  }
                                });
                              },
                            );
                          }).toList(),
                          // Custom Adder Chip
                          ActionChip(
                            label: const Text("+ Custom Skill"),
                            backgroundColor: primaryColor.withOpacity(0.1),
                            labelStyle: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                            onPressed: _showAddCustomSkillDialog,
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // DEADLINE
                      Text("Deadline", style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: primaryColor)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: ListTile(
                              tileColor: isDark ? Colors.grey[850] : Colors.grey[100],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              leading: Icon(Icons.calendar_month, color: primaryColor, size: 20),
                              title: Text(
                                _selectedDate == null
                                    ? "Select Date"
                                    : "${_selectedDate!.day} ${_getMonthName(_selectedDate!.month)} ${_selectedDate!.year}",
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: _selectedDate == null ? FontWeight.normal : FontWeight.bold,
                                ),
                              ),
                              onTap: _pickDate,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: ListTile(
                              tileColor: isDark ? Colors.grey[850] : Colors.grey[100],
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              leading: Icon(Icons.access_time, color: primaryColor, size: 20),
                              title: Text(
                                _selectedTime == null ? "Any Time" : _selectedTime!.format(context),
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: _selectedTime == null ? FontWeight.normal : FontWeight.bold,
                                ),
                              ),
                              trailing: _selectedTime != null
                                  ? IconButton(
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      icon: const Icon(Icons.clear, size: 16, color: Colors.grey),
                                      onPressed: _clearTime,
                                    )
                                  : null,
                              onTap: _pickTime,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),

                      // POST TASK BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _submitTask,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            widget.task != null ? "Save Changes" : "Post Opportunity",
                            style: GoogleFonts.poppins(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}