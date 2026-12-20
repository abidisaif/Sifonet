import 'package:flutter/material.dart';

class CustomTextBodyAuth extends StatelessWidget {
  final String text;

  const CustomTextBodyAuth({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          height: 1.5,
          color: Colors.black87, // أو استخدم لون ثابت من AppColor لو عندك
          fontSize: 15,
        ),
      ),
    );
  }
}
