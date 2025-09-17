import 'package:blinkit_clone/core/theme/app_colors.dart';
import 'package:blinkit_clone/core/utils/responsive.dart';
import 'package:blinkit_clone/view/screens/main_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  TextEditingController mobileNumberController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Infinite sliding images
            Stack(
              children: [
                SizedBox(
                  height: Responsive.heightPercentage(context, 60),
                  width: double.infinity,
                  child: AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      return Stack(
                        children: [
                          Positioned(
                            left: -MediaQuery.of(context).size.width * _animation.value,
                            child: Image.asset(
                              "assets/images/demo/slider_image.png",
                              fit: BoxFit.cover,
                              width: MediaQuery.of(context).size.width * 2,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                // Skip login button
                Positioned(
                  right: 10,
                  top: 40,

                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MainNavigation()));
                        },

                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                            side: const BorderSide(color: Colors.grey),
                          ),
                        ),
                        child: const Text(
                          "Skip login",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        

        SizedBox(height: Responsive.heightPercentage(context, 5)),
            // Logo + Text
            Column(
              children: const [
                Icon(Icons.flash_on, color: Colors.yellow, size: 40),
                SizedBox(height: 8),
                Text(
                  "India's last minute app",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 4),
                Text(
                  "Log In or Sign Up",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
        
            const SizedBox(height: 16),
        
            // Mobile input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: mobileNumberController,
                decoration: InputDecoration(
                  prefixText: "+91 ",
                  hintText: "Enter mobile number",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                maxLengthEnforcement: MaxLengthEnforcement.enforced,
                maxLength: 10,
                keyboardType: TextInputType.phone,
              ),
            ),
        
            const SizedBox(height: 12),
            // Continue Button

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:mobileNumberController.text.length == 10? AppColors.primaryLight: Colors.grey.shade700,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),

                onPressed: () {
                  if(mobileNumberController.text.length < 10){
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Please enter a valid mobile number"),
                      ),
                    );
                  }
                  else if(mobileNumberController.text.length == 10){
                   Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MainNavigation()));
                  }
                },
                child: const Text("Continue",style: TextStyle(color: Colors.white),),
              ),
            ),

            const SizedBox(height: 12),
            // Terms & Privacy
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text(
                "By continuing, you agree to our Terms of service & Privacy policy",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),

          ],
        ),
      ),
    );
  }
}