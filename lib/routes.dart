import 'package:flutter/material.dart';
import 'package:sniffing_ai/home.dart';
import 'package:sniffing_ai/splash.dart';

final Map<String, WidgetBuilder> appRoutes = {
  Splash.routes: (context) => const Splash(),
  SniffingHomePage.routes: (context) => const SniffingHomePage(),
};