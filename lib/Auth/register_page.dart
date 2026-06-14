//import 'package:campus_connect/Auth/login_page.dart';
//import 'package:campus_connect/Auth/profile_setup_page.dart';
//import 'package:campus_connect/widget/input_field.dart';
//import 'package:flutter/material.dart';
//import 'package:supabase_flutter/supabase_flutter.dart';
//import 'package:google_fonts/google_fonts.dart';
//
//class RegisterPage extends StatefulWidget {
//  const RegisterPage({super.key});
//
//  @override
//  State<RegisterPage> createState() => _RegisterPageState();
//}
//
//class _RegisterPageState extends State<RegisterPage> {
//  final _formKey = GlobalKey<FormState>();
//
//  final TextEditingController _nameController = TextEditingController();
//  final TextEditingController _emailController = TextEditingController();
//  final TextEditingController _passwordController = TextEditingController();
//  final TextEditingController _cPasswordController = TextEditingController();
//
//  String role = "student";
//
//  final SupabaseClient _supabase = Supabase.instance.client;
//  bool _isLoading = false;
//
//  Future<void> register() async {
//    final name = _nameController.text.trim();
//    final email = _emailController.text.trim();
//    final password = _passwordController.text.trim();
//
//    setState(() {
//      _isLoading = true;
//    });
//
//    try {
//      final authResponse = await _supabase.auth.signUp(
//        email: email,
//        password: password,
//      );
//      final user = authResponse.user;
//
//      if (user != null) {
//        await _supabase.from('profiles').insert({
//          'id': user.id,
//          'name': name,
//          'email': email,
//          'role': role,
//        });
//      }
//
//      ScaffoldMessenger.of(
//        context,
//      ).showSnackBar(SnackBar(content: Text("Registered Successfully!!")));
//      // Go directly to profile setup instead of login
//      Navigator.pushReplacement(
//        context,
//        MaterialPageRoute(builder: (context) => ProfileSetupPage(role: role)),
//      );
//    } on AuthApiException catch (e) {
//      setState(() {
//        _isLoading = false;
//      });
//      ScaffoldMessenger.of(
//        context,
//      ).showSnackBar(SnackBar(content: Text(e.message)));
//    }
//
//    _nameController.clear();
//    _emailController.clear();
//    _passwordController.clear();
//    _cPasswordController.clear();
//
//    setState(() {
//      _isLoading = false;
//    });
//  }
//
//  @override
//  Widget build(BuildContext context) {
//    return Scaffold(
//      appBar: AppBar(
//        title: const Text("Register"),
//        backgroundColor: const Color.fromARGB(255, 19, 103, 129),
//      ),
//      body: Center(
//        child: SingleChildScrollView(
//          child: SizedBox(
//            width: 300,
//            child: Form(
//              key: _formKey,
//              child: Column(
//                mainAxisAlignment: MainAxisAlignment.center,
//                children: [
//                  Text(
//                    "Create Account",
//                    style: GoogleFonts.concertOne(
//                      fontSize: 30,
//                      fontWeight: FontWeight.bold,
//                      color: const Color.fromARGB(255, 19, 103, 129),
//                    ),
//                  ),
//                  const SizedBox(height: 25),
//                  InputField(
//                    controller: _nameController,
//                    keyboardType: TextInputType.text,
//                    label: "Name",
//                    hint: "Enter Name",
//                    icon: Icons.person,
//                    validator: (value) {
//                      if (value == null || value.isEmpty) {
//                        return "Field is empty!!";
//                      }
//                      return null;
//                    },
//                  ),
//                  const SizedBox(height: 15),
//                  Row(
//                    mainAxisAlignment: MainAxisAlignment.center,
//                    children: [
//                      Expanded(
//                        child: RadioListTile(
//                          title: const Text("Student"),
//                          value: "student",
//                          groupValue: role,
//                          onChanged: (value) {
//                            setState(() {
//                              role = value!;
//                            });
//                          },
//                        ),
//                      ),
//                      Expanded(
//                        child: RadioListTile(
//                          title: const Text("Teacher"),
//                          value: "teacher",
//                          groupValue: role,
//                          onChanged: (value) {
//                            setState(() {
//                              role = value!;
//                            });
//                          },
//                        ),
//                      ),
//                    ],
//                  ),
//                  const SizedBox(height: 15),
//                  InputField(
//                    controller: _emailController,
//                    keyboardType: TextInputType.emailAddress,
//                    label: "Email",
//                    hint: "Enter Email",
//                    icon: Icons.email,
//                    validator: (value) {
//                      if (value == null || value.isEmpty) {
//                        return "Field is empty!!";
//                      }
//                      return null;
//                    },
//                  ),
//                  const SizedBox(height: 15),
//                  InputField(
//                    controller: _passwordController,
//                    keyboardType: TextInputType.visiblePassword,
//                    label: "Password",
//                    hint: "Enter Password",
//                    icon: Icons.lock,
//                    validator: (value) {
//                      if (value == null || value.isEmpty) {
//                        return "Field is empty!!";
//                      }
//                      if (value.length < 8) {
//                        return "Minimum 8 characters required";
//                      }
//                     // if (!RegExp(r'^[a-zA-Z \.]+$').hasMatch(value)) {
//                       // return "Please a valid name!!";
//                      //}
//                      return null;
//                    },
//                  ),
//                  const SizedBox(height: 15),
//                  InputField(
//                    controller: _cPasswordController,
//                    keyboardType: TextInputType.visiblePassword,
//                    label: "Confirm Password",
//                    hint: "Re-enter Password",
//                    icon: Icons.lock,
//                    validator: (value) {
//                      if (value == null || value.isEmpty) {
//                        return "Field is empty!!";
//                      }
//                      if (value != _passwordController.text) {
//                        return "Passwords do not match";
//                      }
//                      return null;
//                    },
//                  ),
//                  const SizedBox(height: 25),
//
//                  ElevatedButton(
//                    onPressed: _isLoading
//                        ? null
//                        : () {
//                            if (_formKey.currentState!.validate()) {
//                              register();
//                            }
//                          },
//                    style: ElevatedButton.styleFrom(
//                      minimumSize: const Size(double.infinity, 45),
//                      backgroundColor: const Color.fromARGB(255, 19, 103, 129),
//                    ),
//                    child: _isLoading
//                        ? const CircularProgressIndicator(color: Colors.white)
//                        : const Text(
//                            "Register",
//                            style: TextStyle(color: Colors.white),
//                          ),
//                  ),
//                  const SizedBox(height: 15),
//                  GestureDetector(
//                    onTap: () {
//                      Navigator.push(
//                        context,
//                        MaterialPageRoute(builder: (_) => const LoginPage()),
//                      );
//                    },
//                    child: const Text(
//                      "Already have an account? Login",
//                      style: TextStyle(color: Colors.blue),
//                    ),
//                  ),
//                ],
//              ),
//            ),
//          ),
//        ),
//      ),
//    );
//  }
//}

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_page.dart';
import '../widget/input_field.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String role = "student";
  bool _isLoading = false;

  final _supabase = Supabase.instance.client;

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() => _isLoading = true);

    try {
      // 1. Create Auth user
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );

      final user = response.user;

      if (user == null) {
        throw "Signup failed. Try again.";
      }

      // 2. Save profile in DB
      await _supabase.from('profiles').insert({
        'id': user.id,
        'name': name,
        'email': email,
        'role': role,
        'is_approved': role == 'student' ? true : false,
      });

      // 3. Sign out immediately so they aren't logged in automatically
      await _supabase.auth.signOut();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registration successful! Please log in with your credentials."),
          backgroundColor: Colors.green,
        ),
      );

      // 4. Go back to Login page
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
      );
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = const Color.fromARGB(255, 19, 103, 129);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Register"),
        backgroundColor: primaryColor,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 320,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[850] : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  blurRadius: 20,
                  color: isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.1),
                )
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Text(
                    "Create Account",
                    style: GoogleFonts.concertOne(
                      fontSize: 26,
                      color: primaryColor,
                    ),
                  ),

                  const SizedBox(height: 20),

                  InputField(
                    controller: _nameController,
                    keyboardType: TextInputType.text,
                    label: "Name",
                    hint: "Enter your name",
                    icon: Icons.person,
                    validator: (v) =>
                        v!.isEmpty ? "Name required" : null,
                  ),

                  const SizedBox(height: 12),

                   Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ChoiceChip(
                        label: const Text("Student"),
                        selected: role == "student",
                        showCheckmark: false,
                        selectedColor: primaryColor,
                        labelStyle: TextStyle(
                          color: role == "student" ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (selected) {
                          if (selected) setState(() => role = "student");
                        },
                      ),
                      ChoiceChip(
                        label: const Text("Teacher"),
                        selected: role == "teacher",
                        showCheckmark: false,
                        selectedColor: primaryColor,
                        labelStyle: TextStyle(
                          color: role == "teacher" ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (selected) {
                          if (selected) setState(() => role = "teacher");
                        },
                      ),
                      ChoiceChip(
                        label: const Text("Admin"),
                        selected: role == "admin",
                        showCheckmark: false,
                        selectedColor: primaryColor,
                        labelStyle: TextStyle(
                          color: role == "admin" ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          fontWeight: FontWeight.bold,
                        ),
                        onSelected: (selected) {
                          if (selected) setState(() => role = "admin");
                        },
                      ),
                    ],
                  ),

                  InputField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    label: "Email",
                    hint: "Enter email",
                    icon: Icons.email,
                    validator: (v) =>
                        v!.isEmpty ? "Email required" : null,
                  ),

                  const SizedBox(height: 12),

                  InputField(
                    controller: _passwordController,
                    keyboardType: TextInputType.visiblePassword,
                    label: "Password",
                    hint: "Enter password",
                    icon: Icons.lock,
                    validator: (v) =>
                        v!.length < 6 ? "Min 6 characters" : null,
                  ),

                  const SizedBox(height: 12),

                  InputField(
                    controller: _confirmPasswordController,
                    keyboardType: TextInputType.visiblePassword,
                    label: "Confirm Password",
                    hint: "Re-enter password",
                    icon: Icons.lock_outline,
                    validator: (v) =>
                        v != _passwordController.text
                            ? "Passwords do not match"
                            : null,
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : register,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text(
                              "Register",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginPage(),
                        ),
                      );
                    },
                    child: const Text("Already have account? Login"),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
