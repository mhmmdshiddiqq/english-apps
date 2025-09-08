import 'package:flutter/material.dart';

class SharedTextFromField extends StatelessWidget {
  final String title;
  final String labelText;
  final TextEditingController controller;
  final bool readOnly;
  final VoidCallback? onTap;
  final bool obsecureText;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;

  const SharedTextFromField({
    super.key,
    required this.title,
    required this.labelText,
    required this.controller,
    this.readOnly = false,
    this.onTap,
    this.obsecureText = false,
    this.validator,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: EdgeInsets.all(20), child: Text(title)),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          obscureText: obsecureText,
          validator: validator,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
            labelText: labelText,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.grey[100],
          ),
        ),
      ],
    );
  }
}
