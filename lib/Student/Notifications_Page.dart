import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> notifications = [
      {
        "title": "Application Accepted",
        "message":
            "Your application for AI Research Assistant has been accepted.",
        "time": "10 min ago",
        "icon": Icons.check_circle,
        "color": Colors.green,
      },
      {
        "title": "New Task Posted",
        "message": "Dr. Rahman posted a new Machine Learning project.",
        "time": "1 hour ago",
        "icon": Icons.work_outline,
        "color": Colors.blue,
      },
      {
        "title": "Application Rejected",
        "message": "Your application for Networking Lab Helper was rejected.",
        "time": "Yesterday",
        "icon": Icons.cancel_outlined,
        "color": Colors.red,
      },
      {
        "title": "Deadline Reminder",
        "message": "UI/UX Design Project application closes tomorrow.",
        "time": "2 days ago",
        "icon": Icons.alarm,
        "color": Colors.orange,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,

        title: Text(
          "Notifications",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),

                  const SizedBox(height: 15),

                  Text(
                    "No Notifications Yet",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: notifications.length,

              itemBuilder: (context, index) {
                final notification = notifications[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),

                  padding: const EdgeInsets.all(18),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      // ICON
                      Container(
                        padding: const EdgeInsets.all(12),

                        decoration: BoxDecoration(
                          color: notification["color"].withOpacity(0.15),

                          borderRadius: BorderRadius.circular(15),
                        ),

                        child: Icon(
                          notification["icon"],
                          color: notification["color"],
                          size: 28,
                        ),
                      ),

                      const SizedBox(width: 15),

                      // TEXT
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              notification["title"],
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              notification["message"],
                              style: GoogleFonts.poppins(
                                color: Colors.grey,
                                height: 1.4,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              notification["time"],
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
