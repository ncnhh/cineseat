import 'package:flutter/material.dart';

import 'screens/booking_screen.dart';
import 'theme/cinema_theme.dart';

void main() => runApp(const CineSeatApp());

class CineSeatApp extends StatelessWidget {
  const CineSeatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineSeat',
      debugShowCheckedModeBanner: false,
      theme: buildCinemaTheme(),
      home: const BookingScreen(),
    );
  }
}
