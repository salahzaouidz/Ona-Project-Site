import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
class Messages {
  void _showSuccessDialog(String message,context) {
    AwesomeDialog(
      width:
          MediaQuery.of(context).size.width > 699
              ? MediaQuery.of(context).size.width / 2
              : MediaQuery.of(context).size.width,
      context: context,
      animType: AnimType.scale,
      dialogType: DialogType.success,
      borderSide: BorderSide(color: Colors.black, width: 1),
      buttonsTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
      padding: EdgeInsets.all(5),
      body: Center(
        child: Text(
          message,
          style: TextStyle(
            color: Colors.black,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      btnOkOnPress: () {},
    ).show();
  }
}
