import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linggaling_app/views/automata_map_screen.dart';
import 'package:linggaling_app/widgets/automata_map.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

void main() {
  testWidgets('draws the automata map with pan and zoom', (tester) async {
    const lexicon = Lexicon(
      <String, Concept>{
        'gurigor': Concept('qFEVER', 's', 'fever / pyrexia'),
        'ulo': Concept('qHEAD', 'b', 'head'),
        'sakit': Concept('qPAIN', 'p', 'pain'),
      },
      <CombinationRow>[],
    );

    await tester.pumpWidget(
      const MaterialApp(home: AutomataMapScreen(lexicon: lexicon)),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AutomataMap), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byTooltip('Recenter'), findsOneWidget);

    await tester.tap(find.byTooltip('Recenter'));
    await tester.pumpAndSettle();
  });
}
