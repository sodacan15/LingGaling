import 'package:flutter/material.dart';
import 'package:linggaling_engine/linggaling_engine.dart';

import '../widgets/automata_map.dart';

/// Full automaton map with pan and zoom.
class AutomataMapScreen extends StatelessWidget {
  final Lexicon lexicon;

  const AutomataMapScreen({super.key, required this.lexicon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Automata')),
      body: AutomataMap(lexicon: lexicon),
    );
  }
}
