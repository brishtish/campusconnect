import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ManageTasksPage extends StatefulWidget {
  const ManageTasksPage({super.key});

  @override
  State<ManageTasksPage> createState() => _ManageTasksPageState();
}

class _ManageTasksPageState extends State<ManageTasksPage> {

  List<Map<String, dynamic>> tasks = [
    {
      "title": "AI Research Assistant",
      "applicants": 12,
      "status": "Open",
    },
    {
      "title": "Flutter App Development",
      "applicants": 8,
      "status": "Open",
    },
    {
      "title": "Networking Lab Support",
      "applicants": 4,
      "status": "Closed",
    },
  ];

  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Task Deleted"),
      ),
    );
  }

  void toggleTaskStatus(int index) {
    setState(() {
      tasks[index]["status"] =
          tasks[index]["status"] == "Open"
              ? "Closed"
              : "Open";
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: Text(
          "Manage Tasks",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: tasks.length,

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
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),

                  decoration: BoxDecoration(
                    color: task["status"] == "Open"
                        ? Colors.green.withOpacity(0.15)
                        : Colors.red.withOpacity(0.15),

                    borderRadius:
                        BorderRadius.circular(20),
                  ),

                  child: Text(
                    task["status"],
                    style: GoogleFonts.poppins(
                      color: task["status"] == "Open"
                          ? Colors.green
                          : Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Row(
                  children: [

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          // Open ApplicantsPage
                        },

                        child: const Text(
                          "Applicants",
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          // Edit Task
                        },

                        child: const Text(
                          "Edit",
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          toggleTaskStatus(index);
                        },

                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.orange,
                        ),

                        child: Text(
                          task["status"] == "Open"
                              ? "Close"
                              : "Reopen",
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          deleteTask(index);
                        },

                        style:
                            ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.red,
                        ),

                        child: const Text(
                          "Delete",
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}