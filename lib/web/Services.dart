import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ona/Services/Manhole.dart';
import 'package:ona/testmap.dart';

class Services extends StatelessWidget {
  const Services({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FB),
      appBar: AppBar(
        title: const Text(
          "Services",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      ),
      body: Center(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            int crossAxisCount = 2; // Default to 2 cards per row (small screen)
        
            // Adjust crossAxisCount based on screen width
            if (constraints.maxWidth > 600) {
              crossAxisCount = 3; // Medium screen
            }
            if (constraints.maxWidth > 900) {
              crossAxisCount = 4; // Large screen
            }
        
            return GridView.count(
              padding: const EdgeInsets.all(10.0),
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 16.0,
              mainAxisSpacing: 16.0,
              childAspectRatio: 1.0, // Adjust as needed
              children: const <Widget>[
                ServiceCard(
                  title: 'Manholes',
                  icon: Icons.circle,
                  onTap: _handleWebDevelopmentTap,
                ),
           /*      ServiceCard(
                  title: 'Mobile App Development',
                  icon: Icons.mobile_friendly,
                  onTap: _handleMobileAppDevelopmentTap,
                ),
                ServiceCard(
                  title: 'UI/UX Design',
                  icon: Icons.design_services,
                  onTap: _handleUIDesignTap,
                ),
                ServiceCard(
                  title: 'Digital Marketing',
                  icon: Icons.campaign,
                  onTap: _handleDigitalMarketingTap,
                ), */
                // Add more ServiceCard widgets here if needed
              ],
            );
          },
        ),
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
     elevation: 4,
      color: Colors.blue,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
      ),
      child: InkWell(
        onTap: (){
             Navigator.push(context , MaterialPageRoute(builder: (context) => ManholeMapPage()));
        },
        borderRadius: BorderRadius.circular(20.0),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                icon,
                size: 100.0, // Adjust icon size if needed
                color: const Color.fromARGB(255, 255, 255, 255),
              ),
              const SizedBox(height: 1.0), // Adjust spacing
              Text(
                title,
                textAlign: TextAlign.center,
                style:  GoogleFonts.poppins(
                  fontSize: 30.0, // Adjust font size
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(221, 255, 255, 255),
                ),
                maxLines: 2, // Prevent overflow
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Example functions to handle taps on the cards
void _handleWebDevelopmentTap() {
  
   var context;
   Navigator.pushReplacement(context as BuildContext, MaterialPageRoute(builder: (context) => ManholeMapPage()));
}

void _handleMobileAppDevelopmentTap() {
  print('Mobile App Development card tapped!');
  // showDialog( ... );
}

void _handleUIDesignTap() {
  print('UI/UX Design card tapped!');
}

void _handleDigitalMarketingTap() {
  print('Digital Marketing card tapped!');
}