import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:ona/loginlogic.dart';
import 'package:ona/widgets/input.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController email = TextEditingController();
  final TextEditingController pass = TextEditingController();
  final _formstatekey = GlobalKey<FormState>();

  bool eyepass = true;
  bool checked = false;
  Map<String, dynamic> users = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true, // Prevents layout issues with keyboard
      body: Stack(
        children: [
          /// Background Image with Blur
          Opacity(
            opacity: 0.3,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/onaLogin.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),

          /// Centered Login Box
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                /// Responsive Width
                double width = constraints.maxWidth * 0.4;
                if (width < 320) width = 320; // Min width
                if (width > 500) width = 500; // Max width

                return ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: constraints.maxHeight, // Prevents page scrolling
                  ),
                  child: SingleChildScrollView(
                    // ignore: sized_box_for_whitespace
                    child: Container(
                      width: width,
                      
                      child: Form(
                        key: _formstatekey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min, // Prevents excess space
                          children: [
                            SizedBox(height: 20),
                            Image.asset(
                              "assets/logoapp.png",
                              width: 60,
                              height: 60,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                            SizedBox(height: 20),

                            /// Login Title
                            Text(
                              'Login',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Securely login to your account',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.black54,
                              ),
                            ),

                            SizedBox(height: 30),

                            /// Email Field
                            Input(
                              controller: email,
                              hintText: "Email",
                              prefixIcon: Icons.email,
                              validator: (value) => value!.isEmpty || !value.contains('@')
                                  ? 'Enter a valid email'
                                  : null,
                            ),

                            SizedBox(height: 15),

                            /// Password Field
                            Input(
                              controller: pass,
                              hintText: "Password",
                              isPassword: true,
                              prefixIcon: Icons.password_outlined,
                              validator: (value) =>
                                  value!.isEmpty ? 'Enter password' : null,
                            ),

                            SizedBox(height: 20),

                            /// Login Button
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFF1E93F3),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 30,
                                ),
                              ),
                              onPressed: () async {
                                if (!_formstatekey.currentState!.validate()) {
                                  return;
                                }
                                login(email.text, pass.text, context);
                              },
                              child: Text(
                                "LOG IN",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                ),
                              ),
                            ),

                            SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
