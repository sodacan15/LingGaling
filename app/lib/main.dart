import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

import 'controllers/settings_controller.dart';
import 'controllers/translate_controller.dart';
import 'data/history_store.dart';
import 'data/seed_data.g.dart';
import 'data/settings_store.dart';
import 'data/sqlite_lexicon_repository.dart';
import 'theme/app_theme.dart';
import 'views/start_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final settings = SettingsController(SharedPreferencesSettingsStore());
  await settings.load();

  // The lexicon is loaded once per app session and reused (F5).
  //
  // On Android, iOS and the Linux desktop it comes from on-device SQLite
  // (Linux through sqflite_common_ffi, see data/desktop_sqlite_io.dart). The
  // web build is a convenience outside the guide's targets and has no sqflite
  // plugin, so it uses the same seed data in memory instead (generated from
  // db/*.sql).
  // TODO(web): the design guide targets Android and iOS only; confirm that a
  // web build stays in scope.
  final Lexicon lexicon =
      kIsWeb ? buildSeedLexicon() : await SqliteLexiconRepository().load();
  final translate = TranslateController(
    lexicon,
    historyStore: SharedPreferencesHistoryStore(),
  );
  await translate.loadHistory();

  runApp(LingGalingApp(settings: settings, translate: translate));
}

class LingGalingApp extends StatelessWidget {
  final SettingsController settings;
  final TranslateController translate;

  const LingGalingApp({
    super.key,
    required this.settings,
    required this.translate,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final current = settings.settings;
        return MaterialApp(
          title: 'LingGaling',
          theme: buildAppTheme(Brightness.light),
          darkTheme: buildAppTheme(Brightness.dark),
          themeMode: current.themeMode,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(current.textScale),
                disableAnimations: current.reduceMotion,
              ),
              child: child!,
            );
          },
          home: StartScreen(settings: settings, translate: translate),
        );
      },
    );
  }
}
