import 'package:flutter/material.dart';

class EventraLogo extends StatelessWidget {
  const EventraLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      width: 60,
      height: 60,
      fit: BoxFit.contain,
    );
  }
}
