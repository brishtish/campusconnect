import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TNotifications extends StatelessWidget {
  const TNotifications({super.key});

  @override
  Widget build(BuildContext context) {

    List<Map<String, dynamic>> notifications = [

      {
        "title": "New Application",
        "message":
            "Annie applied for AI Research Assistant",
        "icon": Icons.person_add,
        "color": Colors.blue,
      },

      {
        "title": "Task Update",
        "message":
            "Networking Lab Helper deadline is tomorrow",
        "icon": Icons.task_alt,
        "color": Colors.orange,
      },

      {
        "title": "Student Accepted",
        "message":
            "John accepted your task invitation",
        "icon": Icons.check_circle,
        "color": Colors.green,
      },

      {
        "title": "System",
        "message":
            "Your profile has been updated",
        "icon": Icons.notifications,
        "color": Colors.purple,
      },
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: Text(
          "Notifications",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(20),

        itemCount: notifications.length,

        itemBuilder: (context, index) {

          final notification =
              notifications[index];

          return Container(
            margin:
                const EdgeInsets.only(bottom: 15),

            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(20),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                    0.05,
                  ),
                  blurRadius: 10,
                ),
              ],
            ),

            child: Row(
              children: [

                CircleAvatar(
                  backgroundColor:
                      notification["color"]
                          .withOpacity(0.15),

                  child: Icon(
                    notification["icon"],
                    color: notification["color"],
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        notification["title"],
                        style:
                            GoogleFonts.poppins(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        notification["message"],
                        style:
                            GoogleFonts.poppins(
                          color: Colors.grey,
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