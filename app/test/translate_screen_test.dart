import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linggaling_app/controllers/settings_controller.dart';
import 'package:linggaling_app/controllers/translate_controller.dart';
import 'package:linggaling_app/data/history_store.dart';
import 'package:linggaling_app/data/settings_store.dart';
import 'package:linggaling_app/models/app_settings.dart';
import 'package:linggaling_app/theme/app_theme.dart';
import 'package:linggaling_app/views/translate_screen.dart';
import 'package:linggaling_app/widgets/pill_chip.dart';
import 'package:linggaling_app/widgets/train_trace.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

void main() {
  const feverConcept = Concept('qFEVER', 's', 'fever / pyrexia');
  const headConcept = Concept('qHEAD', 'b', 'head');
  const feverRow = CombinationRow(
    null,
    null,
    'qFEVER',
    'term',
    'fever',
    'exact',
  );

  Future<void> pumpScreen(WidgetTester tester, Lexicon lexicon) async {
    final controller = TranslateController(lexicon);
    await tester.pumpWidget(
      MaterialApp(home: TranslateScreen(controller: controller)),
    );
  }

  Future<void> translate(WidgetTester tester, String input) async {
    await tester.enterText(find.byType(TextField), input);
    await tester.tap(find.text('Translate'));
    await tester.pump();
  }

  testWidgets('shows the resolved term for a known symptom', (tester) async {
    await pumpScreen(
      tester,
      const Lexicon(
        <String, Concept>{'gurigor': feverConcept},
        <CombinationRow>[feverRow],
      ),
    );

    await translate(tester, 'gurigor');

    expect(find.text('Translated'), findsOneWidget);
    expect(find.text('fever'), findsOneWidget);
    expect(find.text('Exact'), findsOneWidget);
    expect(find.text('qFEVER'), findsOneWidget);
  });

  testWidgets('ignores unknown words and still shows the meaning', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Lexicon(
        <String, Concept>{'gurigor': feverConcept},
        <CombinationRow>[feverRow],
      ),
    );

    await translate(tester, 'gurigor ubing');

    expect(find.text('fever'), findsOneWidget);
    expect(find.text('Ignored: ubing'), findsOneWidget);
  });

  testWidgets('shows a pending term as an Error', (tester) async {
    await pumpScreen(
      tester,
      const Lexicon(
        <String, Concept>{'gurigor': feverConcept},
        <CombinationRow>[
          CombinationRow(null, null, 'qFEVER', 'term', null, null),
        ],
      ),
    );

    await translate(tester, 'gurigor');

    expect(find.text('Error'), findsOneWidget);
    expect(
      find.text('No medical term is defined for this combination yet.'),
      findsOneWidget,
    );
  });

  testWidgets('shows recognized words when the structure is invalid', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Lexicon(<String, Concept>{'ulo': headConcept}, <CombinationRow>[]),
    );

    await translate(tester, 'ulo');

    expect(find.text('Not recognized'), findsOneWidget);
    expect(
      find.text(
        'The words do not form a valid symptom phrase. Check the '
        'order or reword the phrase.',
      ),
      findsOneWidget,
    );
    expect(find.text('Recognized: ulo (head)'), findsOneWidget);
  });

  testWidgets('reports a fully unknown input', (tester) async {
    await pumpScreen(
      tester,
      const Lexicon(<String, Concept>{}, <CombinationRow>[]),
    );

    await translate(tester, 'kamoras');

    expect(find.text('Not recognized'), findsOneWidget);
    expect(find.text('The word'), findsOneWidget);
    expect(find.widgetWithText(PillChip, 'kamoras'), findsWidgets);
    expect(find.text('is not in the lexicon.'), findsOneWidget);
    expect(
      find.text('Check the spelling or reword the phrase.'),
      findsOneWidget,
    );
  });

  testWidgets('renders the result in the dark theme', (tester) async {
    final controller = TranslateController(
      const Lexicon(
        <String, Concept>{'gurigor': feverConcept},
        <CombinationRow>[feverRow],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.dark),
        home: TranslateScreen(controller: controller),
      ),
    );

    await translate(tester, 'gurigor');

    expect(find.text('fever'), findsOneWidget);
    expect(find.text('Translated'), findsOneWidget);
  });

  testWidgets('saves inputs in history and reuses them', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = InMemoryHistoryStore();
    final controller = TranslateController(
      const Lexicon(
        <String, Concept>{'gurigor': feverConcept},
        <CombinationRow>[feverRow],
      ),
      historyStore: store,
    );
    await tester.pumpWidget(
      MaterialApp(home: TranslateScreen(controller: controller)),
    );

    await translate(tester, 'gurigor');

    expect(find.text('Recent'), findsOneWidget);
    expect(find.widgetWithText(PillChip, 'gurigor'), findsOneWidget);
    expect(store.entries.single.input, 'gurigor');

    await tester.enterText(find.byType(TextField), '');
    await tester.tap(find.widgetWithText(PillChip, 'gurigor'));
    await tester.pump();

    expect(find.text('fever'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      'gurigor',
    );
  });

  testWidgets('clears the saved history', (tester) async {
    tester.view.physicalSize = const Size(1200, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = InMemoryHistoryStore();
    final controller = TranslateController(
      const Lexicon(
        <String, Concept>{'gurigor': feverConcept},
        <CombinationRow>[feverRow],
      ),
      historyStore: store,
    );
    await tester.pumpWidget(
      MaterialApp(home: TranslateScreen(controller: controller)),
    );

    await translate(tester, 'gurigor');
    await tester.tap(find.widgetWithText(TextButton, 'Clear'));
    await tester.pump();

    expect(find.text('Recent'), findsNothing);
    expect(store.entries, isEmpty);
  });

  testWidgets('offers copy as text for an accepted result', (tester) async {
    await pumpScreen(
      tester,
      const Lexicon(
        <String, Concept>{'gurigor': feverConcept},
        <CombinationRow>[feverRow],
      ),
    );

    await translate(tester, 'gurigor');

    expect(find.byTooltip('Copy result'), findsOneWidget);
  });

  testWidgets('draws the train map in the How it works tab', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settings = SettingsController(InMemorySettingsStore())
      ..setTraceStyle(TraceStyle.train);
    final controller = TranslateController(
      const Lexicon(
        <String, Concept>{'gurigor': feverConcept},
        <CombinationRow>[feverRow],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: TranslateScreen(controller: controller, settings: settings),
      ),
    );

    await translate(tester, 'gurigor');
    await tester.tap(find.text('How it works'));
    await tester.pump();

    expect(find.byType(TrainTrace), findsOneWidget);
  });
}
