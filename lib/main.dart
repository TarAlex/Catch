import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drop_to_knowledge/app.dart';
import 'package:drop_to_knowledge/application/providers/core_providers.dart';
import 'package:drop_to_knowledge/data/datasources/local/database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait + landscape (allow foldable / tablet layouts).
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Make the status bar transparent so the dark scaffold bleeds through.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // ── Pre-warm infrastructure ───────────────────────────────────────────────
  //
  // Both of these are async singletons that must be ready before the first
  // frame. We initialise them here and pass them into the ProviderScope as
  // overrides so tests can substitute fakes without touching main().

  final prefs = await SharedPreferences.getInstance();

  // Open (and if necessary create + migrate) the SQLite database.
  await DatabaseHelper.instance.database;

  // ── App entry point ───────────────────────────────────────────────────────

  runApp(
    ProviderScope(
      overrides: [
        // Provide the already-initialised SharedPreferences instance so
        // VaultStorageDatasource can use it synchronously.
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const DropToKnowledgeApp(),
    ),
  );
}
