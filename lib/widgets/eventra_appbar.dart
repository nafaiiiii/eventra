import 'package:flutter/material.dart';
import '../screens/organizer/organizer_home_screen.dart';

class EventraApp extends StatelessWidget {
  const EventraApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eventra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: const Color(0xFFF5F5F0),
        fontFamily: 'Roboto',
      ),
      home: const OrganizerDashboard(),
    );
  }
}
