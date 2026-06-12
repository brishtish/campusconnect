import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MyApplicationsPage extends StatefulWidget {
  const MyApplicationsPage({super.key});

  @override
  State<MyApplicationsPage> createState() => _MyApplicationsPageState();
}

class _MyApplicationsPageState extends State<MyApplicationsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> pendingTasks = [
    {
      "title": "AI Research Assistant",
      "teacher": "Dr. Rahman",
      "deadline": "20 May 2026",
    },
  ];

  final List<Map<String, dynamic>> acceptedTasks = [
    {
      "title": "UI/UX Design Project",
      "teacher": "Prof. Anika",
      "deadline": "25 May 2026",
    },
  ];

  final List<Map<String, dynamic>> rejectedTasks = [
    {
      "title": "Networking Lab Helper",
      "teacher": "Mr. Sami",
      "deadline": "18 May 2026",
    },
  ];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget buildTaskCard(
    Map<String, dynamic> task,
    String status,
    Color statusColor,
  ) {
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

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Expanded(
                child: Text(
                  task["title"],
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),

                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  status,
                  style: GoogleFonts.poppins(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            "Teacher: ${task["teacher"]}",
            style: GoogleFonts.poppins(color: Colors.grey),
          ),

          const SizedBox(height: 8),

          Text(
            "Deadline: ${task["deadline"]}",
            style: GoogleFonts.poppins(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget buildTaskList(
    List<Map<String, dynamic>> tasks,
    String status,
    Color statusColor,
  ) {
    if (tasks.isEmpty) {
      return Center(
        child: Text(
          "No applications found",
          style: GoogleFonts.poppins(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: tasks.length,

      itemBuilder: (context, index) {
        return buildTaskCard(tasks[index], status, statusColor);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

        centerTitle: true,

        title: Text(
          "My Applications",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),

        bottom: TabBar(
          controller: _tabController,

          labelColor: const Color(0xFF4F46E5),
          unselectedLabelColor: Colors.grey,

          indicatorColor: const Color(0xFF4F46E5),

          tabs: const [
            Tab(text: "Pending"),
            Tab(text: "Accepted"),
            Tab(text: "Rejected"),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabController,

        children: [
          buildTaskList(pendingTasks, "Pending", Colors.orange),

          buildTaskList(acceptedTasks, "Accepted", Colors.green),

          buildTaskList(rejectedTasks, "Rejected", Colors.red),
        ],
      ),
    );
  }
}
