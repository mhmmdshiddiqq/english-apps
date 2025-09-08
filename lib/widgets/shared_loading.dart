import 'package:flutter/material.dart';

class SharedLoading extends StatelessWidget {
  const SharedLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: 20, width: 20, child: CircularProgressIndicator());
  }
}
