import 'package:flutter/material.dart';
import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:ona/profile.dart';
import 'package:ona/testmap.dart';
import 'package:ona/web/Services.dart';
import 'package:ona/web/agents.dart';
import 'package:ona/web/claim.dart';
import 'package:ona/web/intervention.dart';
import 'package:ona/web/welcomepage.dart';
import 'package:ona/web/workorder.dart';

import 'package:ona/welcomepage3.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _bottomNavIndex = 4; // The index for Bottom Navigation Bar
  final List<Widget> _pages = [
    // Define your 5 pages here
 
    //Welcomepage1(),
    Claim(),
    Workorder(),
    Intervention(),
    Services(),
    WelcomePage(),
  
  ];
  final List<IconData> iconList = [
    Icons.report_problem_sharp,
    Icons.work_outline_outlined,
    Icons.group_work_outlined,
    Icons.design_services_outlined,
  ];
  //final List<String> labels = ["Home", "Analytics", "Settings", "Profile"];
   final List<String> labels = ["Claim", "WorkOrders", "Intervention", "Services"];

  void _onFabTapped() {
    setState(() {
      // Change the page to FAB's specific page (like a map)
      _bottomNavIndex = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The Body content
      body: _pages[_bottomNavIndex],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // Floating Action Button (acts like a navigation item)
      floatingActionButton: SizedBox(
        width: 70,
        height: 70,
        child: FloatingActionButton(
          shape: CircleBorder(),
          onPressed: _onFabTapped,
          backgroundColor: _bottomNavIndex == 4 ? Colors.blue : Colors.white,
          elevation: 5, // Shadow effect
          child: Icon(
            Icons.home,

            color: _bottomNavIndex == 4 ? Colors.white : Colors.black,
            size: 50,
          ),
        ),
      ),

      // Bottom Navigation Bar with Animated Bottom Navigation Bar
      bottomNavigationBar: AnimatedBottomNavigationBar.builder(
        shadow: BoxShadow(
          color: Colors.black,
          blurRadius: 1,
          offset: Offset(0, -0.5),
        ),
        itemCount: iconList.length,
        tabBuilder: (int index, bool isActive) {
          return Column(
            mainAxisAlignment:
                MainAxisAlignment.center, // Vertically center content
            children: [
              Icon(
                iconList[index],
                size: 25, // Icon size
                color:
                    isActive
                        ? const Color.fromARGB(255, 6, 95, 167)
                        : Colors.black,
              ),
              Text(
                labels[index],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500, // Font size for the text
                  color:
                      isActive
                          ? const Color.fromARGB(255, 6, 95, 167)
                          : Colors.black,
                ),
              ),
            ],
          );
        },
        activeIndex: _bottomNavIndex,
        gapLocation: GapLocation.center,
        notchSmoothness: NotchSmoothness.verySmoothEdge,

        ///leftCornerRadius: 32,
        notchMargin: -100,
        gapWidth: 30,
        //rightCornerRadius: 32,
        height: 65, // Set height of the bottom nav bar
        onTap: (index) => setState(() => _bottomNavIndex = index),
      ),
    );
  }
}
