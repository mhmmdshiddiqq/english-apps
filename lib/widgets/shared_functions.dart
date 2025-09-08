import 'package:flutter/material.dart';

class SharedFunctions {
  void showSnackBar(
    BuildContext context, {
    required String message,
    Color? backgroundColor = Colors.red,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        content: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(message, style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
