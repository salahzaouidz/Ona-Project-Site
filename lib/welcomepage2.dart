import 'package:flutter/material.dart';
import 'package:ona/welcomepage1.dart';
import 'package:ona/welcomepage3.dart';
import 'package:ona/widgets/welcomepages.dart';

class Welcomepage2 extends StatelessWidget {
  const Welcomepage2({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => Welcomepage1()),
              (route) => false, // Removes all previous pages
            );
          },
          icon: Icon(Icons.arrow_back),
          color: Colors.black,
          iconSize: 30,
        ),),
      body: Welcomepage(
        photo1: "assets/p2ph1.png",
        photo2: "assets/dot2.png",
        text: "Empowering with tools to enhance sanitation services.",
        btntext: "NEXT",
        nextpage: Welcomepage3(),
      ),
    );
  }
}
