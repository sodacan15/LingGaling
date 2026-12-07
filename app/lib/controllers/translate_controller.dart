import 'package:flutter/foundation.dart';
import 'package:linggaling_engine/linggaling_engine.dart'
    show Lexicon, TranslationResult, TranslationTrace;
import 'package:linggaling_engine/translate_pipeline.dart' as pipeline;

/// Holds the screen state and calls the engine pipeline (design guide 11.1).
class TranslateController extends ChangeNotifier {
  final Lexicon lexicon;

  TranslationTrace? _trace;

  TranslateController(this.lexicon);

  TranslationTrace? get trace => _trace;

  TranslationResult? get result => _trace?.result;

  void translate(String raw) {
    _trace = pipeline.translateWithTrace(raw, lexicon);
    notifyListeners();
  }
}
