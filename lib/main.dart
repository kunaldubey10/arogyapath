import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';

/// App entry point — initialises bindings, orientation, system UI, then runs App
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode for small rural devices
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar so gradient AppBars extend under it
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const App());
}

// ── END OF FILE ──────────────────────────────────────────────────────────────
