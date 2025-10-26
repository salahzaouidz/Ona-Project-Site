import 'package:flutter/material.dart';

class LabeledText extends StatelessWidget {
  final String label;
  final String text;

  const LabeledText({super.key, required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: "Inter",
              fontSize: 18,
              color: Color(0xFF212121), // Dark gray label color
            ),
          ),
          SizedBox(height: 8), // Increased spacing
          Container(
            width: double.infinity-20, // Take full width
            padding: EdgeInsets.symmetric(
              vertical: 16,
              horizontal: 12,
            ), // Adjusted padding
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 206, 234, 254), // Light blue background (matching image)
              borderRadius: BorderRadius.circular(
                10,
              ), // Slightly more rounded corners
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: "Inter",
                color: Color.fromARGB(255, 0, 0, 0),

              ), // Dark gray text color
            ),
          ),
          SizedBox(height: 10,)
        ],
      ),
    );
  }
}
