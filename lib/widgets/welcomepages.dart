import 'package:flutter/material.dart';

class Welcomepage extends StatelessWidget {
  final String photo1;
  final String photo2;
  final String text;
  final String btntext;
  final Widget nextpage;

  const Welcomepage({
    super.key,
    required this.photo1,
    required this.photo2,
    required this.text,
    required this.btntext,
    required this.nextpage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            children: [
              Image.asset(
                photo1,
                width: 300,
                height: 300,
                fit: BoxFit.fitWidth,
                filterQuality: FilterQuality.high,
              ),
              SizedBox(height: 20),
              Text(
                text,
                style: TextStyle(fontSize: 24, fontFamily: "Inter"),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          Image.asset(
            photo2,
            width: 140,
            height: 10,
            fit: BoxFit.cover,
            filterQuality: FilterQuality.high,
          ),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 30),
            child: MaterialButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => nextpage),
                );
              },
              color: Color.fromARGB(255, 24, 173, 236),
              minWidth: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Text(
                btntext,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontFamily: "Inter",
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
