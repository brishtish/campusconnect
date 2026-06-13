import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'applicants_page.dart';

class TNotifications extends StatefulWidget {
  const TNotifications({super.key});

  @override
  State<TNotifications> createState() => _TNotificationsState();
}

class _TNotificationsState extends State<TNotifications> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      final res = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      setState(() {
        _notifications = List<Map<String, dynamic>>.from(res);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAsRead(String id) async {
    try {
      await _supabase.from('notifications').update({'is_read': true}).eq('id', id);
      _loadNotifications();
    } catch (_) {}
  }

  Future<void> _deleteNotification(String id) async {
    try {
      await _supabase.from('notifications').delete().eq('id', id);
      _loadNotifications();
    } catch (_) {}
  }

  Future<void> _clearAll() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      await _supabase.from('notifications').delete().eq('user_id', user.id);
      _loadNotifications();
    } catch (_) {}
  }

  void _onNotificationTap(Map<String, dynamic> notif) async {
    await _markAsRead(notif['id'].toString());
    final taskId = notif['task_id']?.toString() ?? '';

    if (taskId.isNotEmpty && mounted) {
      // Navigate to applicants queue for this task
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ApplicantsPage(taskId: taskId)),
      );
      _loadNotifications();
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: isDark ? Colors.grey[900] : const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(
          "Notifications",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_notifications.isNotEmpty)
            TextButton(
              onPressed: _clearAll,
              child: Text("Clear All", style: TextStyle(color: isDark ? Colors.white : primaryColor, fontWeight: FontWeight.bold)),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadNotifications,
        child: _notifications.isEmpty
            ? ListView(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
                      child: Text(
                        "No notifications yet.",
                        style: GoogleFonts.poppins(color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _notifications.length,
                itemBuilder: (context, index) {
                  final notif = _notifications[index];
                  final String notifId = notif['id'].toString();
                  final bool isRead = notif['is_read'] ?? false;
                  final String type = notif['type'] ?? 'info';
                  final String dateStr = notif['created_at'] ?? '';

                  Color typeColor = Colors.blue;
                  IconData typeIcon = Icons.info_outline;

                  if (type == 'success') {
                    typeColor = Colors.green;
                    typeIcon = Icons.check_circle_outline;
                  } else if (type == 'warning') {
                    typeColor = Colors.red;
                    typeIcon = Icons.warning_amber_rounded;
                  }

                  return Dismissible(
                    key: Key(notifId),
                    onDismissed: (_) => _deleteNotification(notifId),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      color: Colors.red,
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: Card(
                      color: isRead
                          ? (isDark ? Colors.grey[850] : Colors.white)
                          : (isDark ? Colors.grey[800] : Colors.blue[50]?.withOpacity(0.4)),
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: isRead ? BorderSide.none : BorderSide(color: primaryColor.withOpacity(0.3), width: 1.5),
                      ),
                      child: ListTile(
                        onTap: () => _onNotificationTap(notif),
                        leading: CircleAvatar(
                          backgroundColor: typeColor.withOpacity(0.12),
                          child: Icon(typeIcon, color: typeColor),
                        ),
                        title: Text(
                          notif['title'] ?? 'Notification',
                          style: TextStyle(fontWeight: isRead ? FontWeight.normal : FontWeight.bold, fontSize: 14.5),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              notif['description'] ?? '',
                              style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.grey[700]),
                            ),
                            const SizedBox(height: 6),
                            if (dateStr.isNotEmpty)
                              Text(
                                _formatDateTime(dateStr),
                                style: TextStyle(fontSize: 10, color: isDark ? Colors.white60 : Colors.grey[500], fontStyle: FontStyle.italic),
                              ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () => _deleteNotification(notifId),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}