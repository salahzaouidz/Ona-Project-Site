import 'package:flutter/material.dart';
import 'package:ona/home.dart';
import 'package:ona/login.dart';
import 'package:ona/loginlogic.dart';
import 'dart:html' as html;

import 'package:ona/web/welcomepage.dart';


void main() async { // Make main() async
  WidgetsFlutterBinding.ensureInitialized();
    html.document.title = "ONA App";  // ✅ Change the tab title
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(textTheme: TextTheme()),
      home: FutureBuilder<bool>(
        future: islogin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          } else if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Text('Error: ${snapshot.error}'),
              ),
            );
          } else {
            final isLoggedIn = snapshot.data ?? false;
            return isLoggedIn ? Home() : Login();
          }
        },
      ),
    );
  }
}