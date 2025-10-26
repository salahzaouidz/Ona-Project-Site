import 'package:flutter/material.dart';
import 'package:ona/login.dart';
import 'package:ona/loginlogic.dart';
import 'package:ona/welcomepage1.dart';
import 'package:ona/widgets/textlabel.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  _ProfileState createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String username = "null";
  String email = "null";
  String address = "null";
  String job = "null";
  @override
  void initState() {
    super.initState();
    _loadUserdetails();
  }

  Future<void> _loadUserdetails() async {
    final username1 = await getUsername();
    final email1 = await getEmail();
    final address1 = await getAddress();
    final job1 = await getJob();
    setState(() {
      username = username1!;
      email = email1!;
      address = address1!;
      job = job1!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F8FB),
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(80),
        child: Container(
          padding: EdgeInsets.all(10),
          child: AppBar(
            title: Text("My Profile"),
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.black,
              fontSize: 24,
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.mode_edit_outline_outlined,
                  color: Color.fromARGB(255, 32, 161, 216),
                  size: 35,
                ),
              ),
            ],
            leading: IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                deleteToken();
                deleteuserdata();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => Login()),
                  (route) => false,
                );
              },
              color: Color.fromARGB(255, 32, 161, 216),
              iconSize: 35,
            ),
            backgroundColor: Color(0xFFF4F8FB),
          ),
        ),
      ),
    body: SingleChildScrollView( // Wrap the entire body with SingleChildScrollView
  child: Center(
    child: SizedBox(
      width: (MediaQuery.of(context).size.width) / 3,
      child: Column( // Remove the inner SingleChildScrollView
        children: [
          SizedBox(height: 3),
          Image.asset("assets/avatar.png", height: 100, width: 100),
          LabeledText(label: "UserName:", text: username),
          LabeledText(label: "Email:", text: email),
          LabeledText(label: "Address:", text: address),
          LabeledText(label: "Job:", text: job),
        ],
      ),
    ),
  ),
),
    );
  }
}
