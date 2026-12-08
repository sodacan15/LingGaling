import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

import 'controllers/translate_controller.dart';
import 'data/history_store.dart';
import 'data/seed_data.g.dart';
import 'data/sqlite_lexicon_repository.dart';
import 'theme/app_theme.dart';
import 'views/translate_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The lexicon is loaded once per app session and reused (F5).
  //
  // On Android and iOS it comes from on-device SQLite. The web build is a
  // convenience outside the guide's targets and has no sqflite plugin, so it
  // uses the same seed data in memory instead (generated from db/*.sql).
  // TODO(web): the design guide targets Android and iOS only; confirm that a
  // web build stays in scope.
  final Lexicon lexicon =
      kIsWeb ? buildSeedLexicon() : await SqliteLexiconRepository().load();
  final controller = TranslateController(
    lexicon,
    historyStore: SharedPreferencesHistoryStore(),
  );
  await controller.loadHistory();

  runApp(LingGalingApp(controller: controller));
}

class LingGalingApp extends StatelessWidget {
  final TranslateController controller;

  const LingGalingApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LingGaling',
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: TranslateScreen(controller: controller),
    );
  }
}
