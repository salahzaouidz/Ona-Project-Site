import 'package:flutter/material.dart';
import 'package:ona/welcomepage2.dart';
import 'package:ona/widgets/welcomepages.dart';

class Welcomepage1 extends StatelessWidget {
  const Welcomepage1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Welcomepage(
      photo1: "assets/p1ph1.png",
      photo2: "assets/dot1.png",
      text: "Your gateway to efficient sanitation management.",
      btntext: "NEXT",
      nextpage: Welcomepage2(),
    ),
    );
  }
}
