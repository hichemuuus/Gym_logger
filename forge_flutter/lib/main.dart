/// FORGE — Offline-first Gym & Nutrition Tracker.
///
/// All data is stored locally on-device using Isar. There is no remote
/// backend, no AI service, and no network dependency. The app launches
/// fully offline and stays offline.
library forge_flutter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/datasources/local/isar_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait — fitness app is designed for vertical scrolling.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  // Pre-open the Isar database so the first frame doesn't have to wait.
  // We don't need to await the result; providers that depend on Isar will
  // await the same future and the UI shows a loading state until it's ready.
  IsarDatabase.get();

  runApp(const ProviderScope(child: ForgeApp()));
}
