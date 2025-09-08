import 'package:flutter/material.dart';

class SharedRichtext extends StatelessWidget {
  final Widget? text;
  final String textData;
  final String textSpan;

  const SharedRichtext({
    super.key,
    this.text,
    required this.textSpan,
    required this.textData,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(child: text),
        SizedBox(height: 20),
        RichText(
          text: TextSpan(
            text: textData,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            children: [
              TextSpan(
                text: textSpan,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
