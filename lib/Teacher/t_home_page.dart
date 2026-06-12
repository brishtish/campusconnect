//import 'package:flutter/material.dart';
//import 'package:google_fonts/google_fonts.dart';
//class THomePage extends StatelessWidget {
//  const THomePage({super.key});
//
//  @override
//  Widget build(BuildContext context) {
//    return Scaffold(
//      appBar: AppBar(
//        backgroundColor: Colors.transparent,
//        title: Text(
//          "Hello Teacher",
//          style: GoogleFonts.poppins(
//            color: Colors.black,
//            fontSize: 22,
//            fontWeight: FontWeight.bold,
//          ),
//        ),
//      ),
//    );
//  }
//
//  
//}

import 'package:campus_connect/Teacher/applicants_page.dart';
import 'package:campus_connect/Teacher/create_task_page.dart';
import 'package:campus_connect/Teacher/manage_tasks_page.dart';
import 'package:campus_connect/Teacher/t_notifications.dart';
import 'package:campus_connect/Teacher/t_profile_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class THomePage extends StatefulWidget {
  const THomePage({super.key});

  @override
  State<THomePage> createState() => _THomePageState();
}

class _THomePageState extends State<THomePage> {
  List<Map<String, dynamic>> tasks = [
    {
      "title": "AI Research Assistant",
      "applicants": 12,
      "status": "Open",
    },
    {
      "title": "UI/UX Design Project",
      "applicants": 8,
      "status": "Open",
    },
    {
      "title": "Networking Lab Helper",
      "applicants": 5,
      "status": "Closed",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hello Dr. Rahman 👋",
              style: GoogleFonts.poppins(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),

            Text(
              "Teacher Dashboard",
              style: GoogleFonts.poppins(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
  print("Notification Clicked");
  return const TNotifications();
},
                ),
              );
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.black,
            ),
          ),
        ],
      ),
  
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF4F46E5),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  const CreateTaskPage(),
            ),
          );
        },
        child: const Icon(
          Icons.add,
          color: Colors.white,
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // STATISTICS

            Row(
              children: [

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),

                    child: Column(
                      children: [
                        const Icon(
                          Icons.task_alt_rounded,
                          size: 35,
                          color: Color(0xFF4F46E5),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "15",
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          "Tasks",
                          style: GoogleFonts.poppins(),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(20),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),

                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        ),
                      ],
                    ),

                    child: Column(
                      children: [
                        const Icon(
                          Icons.people_alt_rounded,
                          size: 35,
                          color: Colors.deepPurple,
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "38",
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        Text(
                          "Applicants",
                          style: GoogleFonts.poppins(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // SEARCH

            TextField(
              decoration: InputDecoration(
                hintText: "Search students by skill...",

                prefixIcon: const Icon(Icons.search),

                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Row(
            children: [
            
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const ManageTasksPage(),
                      ),
                    );
                  },

                  icon: const Icon(Icons.folder_copy),
                  label: const Text("Manage Tasks"),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            const TProfilePage(),
                      ),
                    );
                  },

                  icon: const Icon(Icons.person),
                  label: const Text("Profile"),

                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),

const SizedBox(height: 30),

Text(
  "Posted Tasks",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // TASK LIST

            ListView.builder(
              itemCount: tasks.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),

              itemBuilder: (context, index) {
                final task = tasks[index];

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
                      ),
                    ],
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      Text(
                        task["title"],
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        "${task["applicants"]} Applicants",
                        style: GoogleFonts.poppins(
                          color: const Color.fromARGB(255, 141, 36, 36),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [

                          Container(
                            padding:
                                const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),

                            decoration: BoxDecoration(
                              color:
                                  task["status"] == "Open"
                                      ? Colors.green
                                          .withOpacity(0.15)
                                      : Colors.red
                                          .withOpacity(0.15),

                              borderRadius:
                                  BorderRadius.circular(20),
                            ),

                            child: Text(
                              task["status"],
                              style: GoogleFonts.poppins(
                                color:
                                    task["status"] == "Open"
                                        ? Colors.green
                                        : Colors.red,
                                fontWeight:
                                    FontWeight.w600,
                              ),
                            ),
                          ),

                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ApplicantsPage(),
                                ),
                              );
                            },

                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color.fromARGB(255, 29, 29, 139),
                            ),

                            child: const Text(
                              "Applicants",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}