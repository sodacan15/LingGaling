import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linggaling_app/controllers/settings_controller.dart';
import 'package:linggaling_app/controllers/translate_controller.dart';
import 'package:linggaling_app/data/settings_store.dart';
import 'package:linggaling_app/views/start_screen.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

void main() {
  testWidgets('shows the launch content and opens the translator', (
    tester,
  ) async {
    final settings = SettingsController(InMemorySettingsStore());
    final translate = TranslateController(
      const Lexicon(<String, Concept>{}, <CombinationRow>[]),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StartScreen(settings: settings, translate: translate),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LingGaling'), findsOneWidget);
    expect(find.text('Ilocano to medical terms'), findsOneWidget);
    expect(
      find.text('Works offline. Inputs stay on your device.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    expect(find.text('Translate'), findsOneWidget);
    expect(find.text('How it works'), findsOneWidget);
  });

  testWidgets('opens the settings screen from the drawer', (tester) async {
    final settings = SettingsController(InMemorySettingsStore());
    final translate = TranslateController(
      const Lexicon(<String, Concept>{}, <CombinationRow>[]),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StartScreen(settings: settings, translate: translate),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Text size'), findsOneWidget);
  });
}
