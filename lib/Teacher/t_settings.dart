import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TSettings extends StatefulWidget {
  const TSettings({super.key});

  @override
  State<TSettings> createState() =>
      _TSettingsState();
}

class _TSettingsState
    extends State<TSettings> {

  bool darkMode = false;
  bool taskNotifications = true;
  bool applicationNotifications = true;
  bool emailNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: Text(
          "Settings",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: ListView(
        padding: const EdgeInsets.all(20),

        children: [

          Text(
            "Appearance",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: SwitchListTile(
              title: const Text("Dark Mode"),
              value: darkMode,
              onChanged: (value) {
                setState(() {
                  darkMode = value;
                });
              },
            ),
          ),

          const SizedBox(height: 20),

          Text(
            "Notifications",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: SwitchListTile(
              title:
                  const Text("Task Notifications"),
              value: taskNotifications,
              onChanged: (value) {
                setState(() {
                  taskNotifications = value;
                });
              },
            ),
          ),

          Card(
            child: SwitchListTile(
              title: const Text(
                "Application Notifications",
              ),
              value: applicationNotifications,
              onChanged: (value) {
                setState(() {
                  applicationNotifications = value;
                });
              },
            ),
          ),

          Card(
            child: SwitchListTile(
              title:
                  const Text("Email Notifications"),
              value: emailNotifications,
              onChanged: (value) {
                setState(() {
                  emailNotifications = value;
                });
              },
            ),
          ),

          const SizedBox(height: 20),

          Text(
            "Account",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Edit Profile"),
            trailing:
                const Icon(Icons.arrow_forward_ios),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("Change Password"),
            trailing:
                const Icon(Icons.arrow_forward_ios),
            onTap: () {},
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: () {},

            icon: const Icon(Icons.logout),

            label: const Text("Logout"),

            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              minimumSize:
                  const Size(double.infinity, 50),
            ),
          ),
        ],
      ),
    );
  }
}