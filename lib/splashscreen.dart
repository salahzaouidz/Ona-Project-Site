import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ona/welcomepage1.dart'; // Import the next page

class SplashPage extends StatefulWidget {
  @override
  _SplashPageState createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();

    // Delay for 4 seconds and navigate to HomePage
    Timer(Duration(seconds: 5), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Welcomepage1()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
 return Scaffold(
  body: SizedBox.expand( // Expands to full screen
    child: Image.asset(
      'assets/splash.png',
      fit: BoxFit.cover, // Covers the entire screen
    ),
  ),
);// Fullscreen image
  }
}
