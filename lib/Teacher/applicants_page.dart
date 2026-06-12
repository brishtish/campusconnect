import 'package:campus_connect/Teacher/students_profile_page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';


class ApplicantsPage extends StatefulWidget {
  const ApplicantsPage({super.key});

  @override
  State<ApplicantsPage> createState() => _ApplicantsPageState();
}

class _ApplicantsPageState extends State<ApplicantsPage> {

  List<Map<String, dynamic>> applicants = [
    {
      "name": "Annie",
      "department": "CSE",
      "rating": 4.8,
      "availability": "Available",
      "location": "In Campus",
      "skills": ["Flutter", "Firebase"],
    },
    {
      "name": "John",
      "department": "CSE",
      "rating": 4.5,
      "availability": "Busy",
      "location": "Out of Campus",
      "skills": ["Python", "AI"],
    },
  ];

  void showPreview(Map<String, dynamic> applicant) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(applicant["name"]),

          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text("Department: ${applicant["department"]}"),
              const SizedBox(height: 8),

              Text("Rating: ⭐ ${applicant["rating"]}"),
              const SizedBox(height: 8),

              Text("Status: ${applicant["availability"]}"),
              const SizedBox(height: 8),

              Text("Location: ${applicant["location"]}"),
              const SizedBox(height: 8),

              Text("Skills: ${applicant["skills"].join(", ")}"),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  void openFullProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const StudentProfilePage(),
      ),
    );
  }

  void acceptApplicant(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$name Accepted")),
    );
  }

  void rejectApplicant(String name) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$name Rejected")),
    );
  }

  Color statusColor(String status) {
    return status == "Available" ? Colors.green : Colors.red;
  }

  Icon locationIcon(String location) {
    return location == "In Campus"
        ? const Icon(Icons.school, color: Colors.blue)
        : const Icon(Icons.home, color: Colors.orange);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: Text(
          "Applicants",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: applicants.length,

        itemBuilder: (context, index) {
          final applicant = applicants[index];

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // NAME
                Text(
                  applicant["name"],
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  "${applicant["department"]} • ⭐ ${applicant["rating"]}",
                  style: GoogleFonts.poppins(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 10),

                // STATUS + LOCATION
                Row(
                  children: [

                    // Availability
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor(applicant["availability"])
                            .withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        applicant["availability"],
                        style: GoogleFonts.poppins(
                          color: statusColor(applicant["availability"]),
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Location icon
                    locationIcon(applicant["location"]),

                    const SizedBox(width: 5),

                    Text(
                      applicant["location"],
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // SKILLS
                Wrap(
                  spacing: 8,
                  children: List.generate(
                    applicant["skills"].length,
                    (i) => Chip(
                      label: Text(applicant["skills"][i]),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // ACTIONS: Preview + Profile
                Row(
                  children: [

                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          showPreview(applicant);
                        },
                        child: const Text("Preview"),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          openFullProfile();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4F46E5),
                        ),
                        child: const Text("Profile"),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // ACCEPT / REJECT
                Row(
                  children: [

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          acceptApplicant(applicant["name"]);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text("Accept"),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          rejectApplicant(applicant["name"]);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text("Reject"),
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