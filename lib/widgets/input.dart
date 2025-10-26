import 'package:flutter/material.dart';

class Input extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final VoidCallback? prefixIconFunc;
  final IconData? suffixIcon;
  final VoidCallback? suffixIconFunc;
  final bool isPassword;
  final String? Function(String?)? validator; // Add validator property

  const Input({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.prefixIconFunc,
    this.suffixIcon,
    this.suffixIconFunc,
    this.isPassword = false,
    this.validator, // Initialize validator
  });

  @override
  _InputState createState() => _InputState();
}

class _InputState extends State<Input> {
  late bool obscureText;

  @override
  void initState() {
    super.initState();
    obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      child: TextFormField( // Use TextFormField
      style: TextStyle(fontFamily: "Inter",color: Colors.black),
        controller: widget.controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          prefixIcon: widget.prefixIcon != null
              ? IconButton(
                  onPressed: widget.prefixIconFunc,
                  icon: Icon(
                    widget.prefixIcon,
                    color: Color.fromARGB(255, 24, 173, 236),
                  ),
                )
              : null,
          suffixIcon: widget.isPassword
              ? IconButton(
                  onPressed: () {
                    setState(() {
                      obscureText = !obscureText;
                    });
                  },
                  icon: Icon(
                    obscureText ? Icons.visibility_off : Icons.visibility,
                    color: Color.fromARGB(255, 24, 173, 236),
                  ),
                )
              : (widget.suffixIcon != null
                  ? IconButton(
                      onPressed: widget.suffixIconFunc,
                      icon: Icon(
                        widget.suffixIcon,
                        color: Color.fromARGB(255, 24, 173, 236),
                      ),
                    )
                  : null),
          labelText: widget.hintText,
          labelStyle: const TextStyle(
            fontSize: 20,
            color: Colors.black,
            fontWeight: FontWeight.bold,
            //fontFamily: "Inter",
          ),
          errorStyle: TextStyle(height: 0,fontFamily: "inter" ,fontSize: 0, fontWeight: FontWeight.bold,color: const Color.fromARGB(255, 126, 11, 3)),
          
          contentPadding: const EdgeInsets.all(16),
          filled: true,
          fillColor: Colors.grey[200],
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.black, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.blue, width: 2.5),

          ),
          errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                gapPadding: 0,
            borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
              focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.red, width: 2),
              )
        ),
        validator: widget.validator, // Add validator to TextFormField
      ),
    );
  }
}