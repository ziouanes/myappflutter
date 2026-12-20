import 'package:flutter/material.dart';
import 'pages/home.page.dart';
import 'pages/calculs.page.dart';
import 'pages/courses.page.dart';
import 'pages/media.page.dart';
import 'pages/students.page.dart';
import 'pages/weather.page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Demo Flutter',
      // Table des routes
      routes: {
        '/home': (context) => const Home(),
        '/calcule': (context) => const Calculs(),
        '/media': (context) => const Media(),
        '/weather': (context) => const Weather(),
        '/students': (context) => const Students(),
        '/courses': (context) => const Courses(),
      },
      initialRoute: '/home',
    );
  }
}
