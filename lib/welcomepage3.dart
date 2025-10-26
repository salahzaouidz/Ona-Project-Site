import 'package:flutter/material.dart';
import 'package:ona/login.dart';
import 'package:ona/welcomepage2.dart';
import 'package:ona/widgets/welcomepages.dart';

class Welcomepage3 extends StatelessWidget {
  const Welcomepage3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: IconButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => Welcomepage2()),
              (route) => false, // Removes all previous pages
            );
          },
          icon: Icon(Icons.arrow_back),
          color: Colors.black,
          iconSize: 30,
        ),),
      body: Welcomepage(
        photo1: "assets/p3ph1.png",
        photo2: "assets/dot3.png",
        text: "Stay connected,\nstreamline your workflow \n—all in one place.",
        btntext: "GET STARTED",
        nextpage: Login(),
      ),
    );
  }
}
