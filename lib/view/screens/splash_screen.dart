import 'package:flutter/material.dart';

import 'authentication/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
      //  color: Colors.orange, // fallback background
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: Image.asset(
            "assets/images/splash_logo.png",
            width: 200, // adjust as needed
          ),
        ),
      ),
    );
  }
}






