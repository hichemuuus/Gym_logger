// FORGE — AI Gym Logger & Nutrition Coach
// Flutter port of the FORGE web app.
//
// Backend: the Next.js API at the URL configured in lib/core/constants.dart.
// To run on Android emulator: use http://10.0.2.2:3000
// To run on a physical device: use your dev machine's LAN IP, e.g. http://192.168.1.50:3000
// For production: deploy the Next.js backend and set its HTTPS URL here.

library forge_flutter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait — fitness app is designed for vertical scrolling
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Transparent system bars — Flutter controls the color via AnnotatedRegion
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  runApp(const ProviderScope(child: ForgeApp()));
}
