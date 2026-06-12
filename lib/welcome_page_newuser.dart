import 'package:campus_connect/Auth/auth_gate.dart';
import 'package:flutter/material.dart';

class WelcomePageNewUser extends StatelessWidget {
  const WelcomePageNewUser({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 105, 153, 249),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Welcome to CAMPUS CONNECT", style: TextStyle(fontSize: 30)),
            SizedBox(height: 15),
            Text("A Teacher-Student Collaboration Platform", style: TextStyle(fontSize: 15,color: const Color.fromARGB(255, 20, 15, 15)),textAlign: TextAlign.center,),
            SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:  Color.fromARGB(255, 4, 72, 132),
              ),
              onPressed: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => AuthGate()));
              },
              child: Text("Get Started", style: TextStyle(fontSize: 20,color: const Color.fromARGB(255, 243, 209, 209))),
            ),
            //Image.asset('assets/images/f1.png',height: 300,fit: BoxFit.fill,),
          ],
        ),
      ),
    );
  }
}