import 'package:supabase_flutter/supabase_flutter.dart';

class DeadlineChecker {
  static DateTime? parseDeadline(String deadlineStr) {
    if (deadlineStr.isEmpty) return null;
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

        const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        final monthIndex = months.indexWhere((m) => monthName.toLowerCase().startsWith(m.toLowerCase()));
        final month = monthIndex != -1 ? monthIndex + 1 : null;

        if (day != null && month != null && year != null) {
          int hour = 23;
          int minute = 59;

          if (timePart != null) {
            final timeParts = timePart.split(' ');
            if (timeParts.length == 2) {
              final timeStr = timeParts[0];
              final ampm = timeParts[1];
              final hm = timeStr.split(':');
              if (hm.length == 2) {
                int? h = int.tryParse(hm[0]);
                final m = int.tryParse(hm[1]);
                if (h != null && m != null) {
                  if (ampm.toUpperCase() == 'PM' && h < 12) {
                    h += 12;
                  } else if (ampm.toUpperCase() == 'AM' && h == 12) {
                    h = 0;
                  }
                  hour = h;
                  minute = m;
                }
              }
            }
          }
          return DateTime(year, month, day, hour, minute);
        }
      }
    } catch (_) {}
    return DateTime.tryParse(deadlineStr);
  }

  static Future<void> checkAndTriggerNotifications(SupabaseClient supabase, String userId, bool isTeacher) async {
    try {
      if (isTeacher) {
        // Fetch teacher's open tasks
        final tasks = await supabase
            .from('tasks')
            .select()
            .eq('teacher_id', userId)
            .eq('status', 'Open');

        final now = DateTime.now();

        for (var t in tasks as List) {
          final deadlineStr = t['deadline']?.toString() ?? '';
          final deadline = parseDeadline(deadlineStr);
          if (deadline == null) continue;

          if (now.isAfter(deadline)) {
            final taskId = t['id'].toString();
            final taskTitle = t['title'] ?? 'Untitled';

            // Check if deadline passed notification already exists
            final existing = await supabase
                .from('notifications')
                .select('id')
                .eq('user_id', userId)
                .eq('title', 'Deadline Passed ⚠️')
                .eq('task_id', taskId);

            if ((existing as List).isEmpty) {
              // 1. Create notification for teacher
              await supabase.from('notifications').insert({
                'user_id': userId,
                'title': 'Deadline Passed ⚠️',
                'description': 'The deadline for your task "$taskTitle" has passed.',
                'type': 'warning',
                'task_id': taskId,
              });

              // 2. Proactively close the task in tasks table
              await supabase
                  .from('tasks')
                  .update({'status': 'Closed'})
                  .eq('id', taskId);
            }
          }
        }
      } else {
        // Fetch all open tasks (applicable to students)
        final tasks = await supabase
            .from('tasks')
            .select()
            .eq('status', 'Open');

        final now = DateTime.now();

        for (var t in tasks as List) {
          final deadlineStr = t['deadline']?.toString() ?? '';
          final deadline = parseDeadline(deadlineStr);
          if (deadline == null) continue;

          final reminderInterval = t['reminder_interval']?.toString() ?? 'none';
          if (reminderInterval == 'none') continue;

          final diff = deadline.difference(now);
          bool isApproaching = false;

          if (reminderInterval == '10m') {
            isApproaching = diff.inMinutes > 0 && diff.inMinutes <= 10;
          } else if (reminderInterval == '15m') {
            isApproaching = diff.inMinutes > 0 && diff.inMinutes <= 15;
          } else if (reminderInterval == '30m') {
            isApproaching = diff.inMinutes > 0 && diff.inMinutes <= 30;
          } else if (reminderInterval == '1h') {
            isApproaching = diff.inMinutes > 0 && diff.inMinutes <= 60;
          }

          if (isApproaching) {
            final taskId = t['id'].toString();
            final taskTitle = t['title'] ?? 'Untitled';

            // Check if student already has a reminder notification for this task
            final existing = await supabase
                .from('notifications')
                .select('id')
                .eq('user_id', userId)
                .eq('title', 'Deadline Reminder ⏰')
                .eq('task_id', taskId);

            if ((existing as List).isEmpty) {
              await supabase.from('notifications').insert({
                'user_id': userId,
                'title': 'Deadline Reminder ⏰',
                'description': 'The deadline for "$taskTitle" is approaching soon!',
                'type': 'info',
                'task_id': taskId,
              });
            }
          }
        }
      }
    } catch (_) {}
  }
}
