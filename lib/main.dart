import 'package:flutter/material.dart';

import 'app/app.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await configureDependencies();
  } catch (_) {
    // Without local storage the app cannot work, so say so instead of
    // showing a blank screen.
    runApp(const _StartupErrorApp());
    return;
  }

  runApp(const WhatsCookingApp());
}

class _StartupErrorApp extends StatelessWidget {
  const _StartupErrorApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(28),
            child: Text(
              'The app could not start because local storage is unavailable. '
              'Please restart the app or reinstall it.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
