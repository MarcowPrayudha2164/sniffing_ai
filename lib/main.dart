import 'package:flutter/material.dart';
import 'package:sniffing_ai/routes.dart';
import 'package:sniffing_ai/splash.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: 'Nunito',
        scaffoldBackgroundColor: Colors.grey[50],
      ),
      routes: appRoutes,
      debugShowCheckedModeBanner: false,
      initialRoute: Splash.routes,
    );
  }
}
