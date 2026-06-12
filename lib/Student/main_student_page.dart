import 'package:campus_connect/Student/MyApplications_Page.dart';
import 'package:campus_connect/Student/Notifications_Page.dart';
import 'package:flutter/material.dart';

import 'home_page.dart';

import 'student_profile_page.dart';

class MainStudentPage extends StatefulWidget {
  const MainStudentPage({super.key});

  @override
  State<MainStudentPage> createState() => _MainStudentPageState();
}

class _MainStudentPageState extends State<MainStudentPage> {
  int currentIndex = 0;

  final List<Widget> pages = const [
    HomePage(),
    MyApplicationsPage(),
    NotificationsPage(),
    StudentProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // THIS IS THE KEY → keeps page switching
      body: IndexedStack(index: currentIndex, children: pages),

      // BOTTOM NAVIGATION CONTROLS EVERYTHING
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,

        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        type: BottomNavigationBarType.fixed,

        selectedItemColor: const Color(0xFF4F46E5),
        unselectedItemColor: Colors.grey,

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Tasks"),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: "Applications",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: "Alerts",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }
}
