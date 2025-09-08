import 'package:aplikasi_bahasa_inggris/pages/auth/login/login_page.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_button.dart';
import 'package:flutter/material.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: screenHeight * 0.5,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/pattern_bg.png'),
                    repeat: ImageRepeat.repeat,
                    opacity: 0.5,
                  ),
                ),
                child: Card(
                  margin: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.1,
                    vertical: screenHeight * 0.05,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Image.asset('assets/images/onboarding1.png'),
                    ),
                  ),
                ),
              ),

              Container(
                height: screenHeight * 0.5,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/pattern_bg.png'),
                    repeat: ImageRepeat.repeat,
                    opacity: 0.5,
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.08,
                    vertical: screenHeight * 0.05,
                  ),
                  child: Column(
                    children: [
                      Divider(
                        color: Colors.black,
                        thickness: 1,
                        endIndent: screenWidth * 0.25,
                        indent: screenWidth * 0.25,
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Text(
                        'Welcome To TalkSmart',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: screenWidth * 0.08,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'Platform to Practice Your English Skill',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.03),
                      Divider(
                        color: Colors.black,
                        thickness: 1,
                        endIndent: screenWidth * 0.25,
                        indent: screenWidth * 0.25,
                      ),
                      SizedBox(height: screenHeight * 0.05),
                      SharedButton(
                        title: Text(
                          'Get Started',
                          style: TextStyle(fontSize: screenWidth * 0.05),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => LoginPage(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
