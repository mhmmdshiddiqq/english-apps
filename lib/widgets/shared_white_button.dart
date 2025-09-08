import 'package:flutter/material.dart';

class SharedWhiteButton extends StatelessWidget {
  final Widget title;
  final void Function()? onPressed;

  const SharedWhiteButton({
    super.key,
    required this.title,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        minimumSize: Size(100, 50),
      ),
      child: title,
    );
  }
}
