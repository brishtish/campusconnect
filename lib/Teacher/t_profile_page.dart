//import 'package:flutter/material.dart';
//import 'package:google_fonts/google_fonts.dart';
//class TProfilePage extends StatelessWidget {
//  const TProfilePage({super.key});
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

//import 'package:flutter/material.dart';
//import 'package:google_fonts/google_fonts.dart';
//
//class TProfilePage extends StatelessWidget {
//  const TProfilePage({super.key});
//
//  @override
//  Widget build(BuildContext context) {
//    return Scaffold(
//      backgroundColor: const Color(0xFFF5F7FB),
//
//      appBar: AppBar(
//        title: Text(
//          "Teacher Profile",
//          style: GoogleFonts.poppins(
//            fontWeight: FontWeight.bold,
//          ),
//        ),
//      ),
//
//      body: SingleChildScrollView(
//        padding: const EdgeInsets.all(20),
//
//        child: Column(
//          children: [
//
//            // PROFILE CARD
//
//            Container(
//              width: double.infinity,
//              padding: const EdgeInsets.all(25),
//
//              decoration: BoxDecoration(
//                color: Colors.white,
//                borderRadius: BorderRadius.circular(20),
//
//                boxShadow: [
//                  BoxShadow(
//                    color: Colors.black.withOpacity(0.05),
//                    blurRadius: 10,
//                  ),
//                ],
//              ),
//
//              child: Column(
//                children: [
//
//                  const CircleAvatar(
//                    radius: 50,
//                    backgroundColor: Color(0xFF4F46E5),
//                    child: Icon(
//                      Icons.person,
//                      color: Colors.white,
//                      size: 50,
//                    ),
//                  ),
//
//                  const SizedBox(height: 15),
//
//                  Text(
//                    "Dr. Rahman",
//                    style: GoogleFonts.poppins(
//                      fontSize: 22,
//                      fontWeight: FontWeight.bold,
//                    ),
//                  ),
//
//                  const SizedBox(height: 5),
//
//                  Text(
//                    "Computer Science Department",
//                    style: GoogleFonts.poppins(
//                      color: Colors.grey,
//                    ),
//                  ),
//
//                  const SizedBox(height: 5),
//
//                  Text(
//                    "rahman@university.edu",
//                    style: GoogleFonts.poppins(),
//                  ),
//                ],
//              ),
//            ),
//
//            const SizedBox(height: 20),
//
//            // STATISTICS
//
//            Row(
//              children: [
//
//                Expanded(
//                  child: Container(
//                    padding: const EdgeInsets.all(20),
//
//                    decoration: BoxDecoration(
//                      color: Colors.white,
//                      borderRadius: BorderRadius.circular(20),
//                    ),
//
//                    child: Column(
//                      children: [
//
//                        const Icon(
//                          Icons.task_alt,
//                          color: Color(0xFF4F46E5),
//                          size: 35,
//                        ),
//
//                        const SizedBox(height: 10),
//
//                        Text(
//                          "15",
//                          style: GoogleFonts.poppins(
//                            fontSize: 22,
//                            fontWeight: FontWeight.bold,
//                          ),
//                        ),
//
//                        Text(
//                          "Tasks Posted",
//                          style: GoogleFonts.poppins(),
//                        ),
//                      ],
//                    ),
//                  ),
//                ),
//
//                const SizedBox(width: 15),
//
//                Expanded(
//                  child: Container(
//                    padding: const EdgeInsets.all(20),
//
//                    decoration: BoxDecoration(
//                      color: Colors.white,
//                      borderRadius: BorderRadius.circular(20),
//                    ),
//
//                    child: Column(
//                      children: [
//
//                        const Icon(
//                          Icons.people,
//                          color: Colors.green,
//                          size: 35,
//                        ),
//
//                        const SizedBox(height: 10),
//
//                        Text(
//                          "38",
//                          style: GoogleFonts.poppins(
//                            fontSize: 22,
//                            fontWeight: FontWeight.bold,
//                          ),
//                        ),
//
//                        Text(
//                          "Students Hired",
//                          style: GoogleFonts.poppins(),
//                        ),
//                      ],
//                    ),
//                  ),
//                ),
//              ],
//            ),
//
//            const SizedBox(height: 25),
//
//            // ACTION BUTTONS
//
//            SizedBox(
//              width: double.infinity,
//
//              child: ElevatedButton.icon(
//                onPressed: () {},
//
//                icon: const Icon(Icons.edit),
//
//                label: const Text("Edit Profile"),
//
//                style: ElevatedButton.styleFrom(
//                  backgroundColor: const Color(0xFF4F46E5),
//                  foregroundColor: Colors.white,
//                  padding: const EdgeInsets.symmetric(
//                    vertical: 15,
//                  ),
//                ),
//              ),
//            ),
//
//            const SizedBox(height: 12),
//
//            SizedBox(
//              width: double.infinity,
//
//              child: OutlinedButton.icon(
//                onPressed: () {},
//
//                icon: const Icon(Icons.logout),
//
//                label: const Text("Logout"),
//
//                style: OutlinedButton.styleFrom(
//                  padding: const EdgeInsets.symmetric(
//                    vertical: 15,
//                  ),
//                ),
//              ),
//            ),
//          ],
//        ),
//      ),
//    );
//  }
//}


import 'package:campus_connect/Teacher/t_settings.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

//import 'teacher_settings_page.dart';

class TProfilePage extends StatelessWidget {
  const TProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      body: SingleChildScrollView(
        child: Column(
          children: [

            // HEADER

            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 60,
                bottom: 30,
              ),

              decoration: const BoxDecoration(
                color: Color(0xFF7C5CDB),

                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),

              child: Column(
                children: [

                  const CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white,

                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: AssetImage(
                        "assets/images/teacher.jpg",
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    "Dr. Rahman",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    "rahman@campus.edu",
                    style: GoogleFonts.poppins(
                      color: Colors.white70,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),

                    child: Text(
                      "Computer Science",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceEvenly,

                    children: [

                      _statCard(
                        "15",
                        "Tasks",
                      ),

                      _statCard(
                        "4",
                        "Active",
                      ),

                      _statCard(
                        "4.8",
                        "Rating",
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // TEACHER INFO

            _sectionCard(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    "Teacher Information",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  infoRow(
                    "Department",
                    "Computer Science & Engineering",
                  ),

                  infoRow(
                    "Office",
                    "Room 403",
                  ),

                  infoRow(
                    "Designation",
                    "Assistant Professor",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // RECENT TASKS

            _sectionCard(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(
                    "Recent Tasks",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 15),

                  taskTile(
                    "AI Research Assistant",
                  ),

                  taskTile(
                    "UI/UX Design Project",
                  ),

                  taskTile(
                    "Networking Lab Helper",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // SETTINGS

            Container(
              margin:
                  const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(18),
              ),

              child: ListTile(
                leading:
                    const Icon(Icons.settings),

                title: const Text("Settings"),

                trailing: const Icon(
                  Icons.arrow_forward_ios,
                ),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const TSettings(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 15),

            // LOGOUT

            Container(
              margin:
                  const EdgeInsets.symmetric(
                horizontal: 20,
              ),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(18),

                border: Border.all(
                  color: Colors.red.shade200,
                ),
              ),

              child: ListTile(
                leading: const Icon(
                  Icons.logout,
                  color: Colors.red,
                ),

                title: const Text(
                  "Logout",
                  style: TextStyle(
                    color: Colors.red,
                  ),
                ),

                onTap: () {},
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget taskTile(String title) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 10,
      ),

      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: const Color(0xFFF3EFFB),
        borderRadius:
            BorderRadius.circular(15),
      ),

      child: Row(
        children: [

          const Icon(
            Icons.task_alt,
            color: Colors.green,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget infoRow(
    String title,
    String value,
  ) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 12),

      child: Row(
        children: [

          Expanded(
            flex: 2,
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            flex: 3,
            child: Text(
              value,
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required Widget child,
  }) {
    return Container(
      margin:
          const EdgeInsets.symmetric(
        horizontal: 20,
      ),

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
      ),

      child: child,
    );
  }

  Widget _statCard(
    String value,
    String title,
  ) {
    return Container(
      width: 90,
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white24,
        borderRadius:
            BorderRadius.circular(18),
      ),

      child: Column(
        children: [

          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),

          Text(
            title,
            style: GoogleFonts.poppins(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}