import 'package:flutter/foundation.dart';
import 'package:linggaling_engine/linggaling_engine.dart'
    show Lexicon, Status, TranslationResult, TranslationTrace;
import 'package:linggaling_engine/translate_pipeline.dart' as pipeline;

import '../data/history_store.dart';
import '../models/history_entry.dart';

/// Holds the screen state and calls the engine pipeline (design guide 11.1).
class TranslateController extends ChangeNotifier {
  static const int maxHistory = 20;

  final Lexicon lexicon;
  final HistoryStore historyStore;

  TranslationTrace? _trace;
  List<HistoryEntry> _history = <HistoryEntry>[];

  TranslateController(this.lexicon, {HistoryStore? historyStore})
      : historyStore = historyStore ?? InMemoryHistoryStore();

  TranslationTrace? get trace => _trace;

  TranslationResult? get result => _trace?.result;

  List<HistoryEntry> get history => List<HistoryEntry>.unmodifiable(_history);

  /// Loads the saved history (a no-op for the in-memory store).
  Future<void> loadHistory() async {
    _history = await historyStore.load();
    notifyListeners();
  }

  void translate(String raw) {
    _trace = pipeline.translateWithTrace(raw, lexicon);
    final input = raw.trim();
    if (input.isNotEmpty) _record(input);
    notifyListeners();
  }

  /// Puts a saved input back into the pipeline.
  void reuse(HistoryEntry entry) => translate(entry.input);

  Future<void> clearHistory() async {
    _history = <HistoryEntry>[];
    await historyStore.save(_history);
    notifyListeners();
  }

  void clear() {
    _trace = null;
    notifyListeners();
  }

  void _record(String input) {
    _history = <HistoryEntry>[
      HistoryEntry(
        input: input,
        timestamp: DateTime.now(),
        summary: _summary(_trace!.result),
      ),
      ..._history.where((entry) => entry.input != input),
    ].take(maxHistory).toList();
    historyStore.save(_history);
  }

  static String _summary(TranslationResult result) {
    if (result.status == Status.accepted) {
      return result.clauses
          .map((clause) => clause.term ?? clause.key)
          .join(', ');
    }
    return result.failedWord == null
        ? result.reason
        : '${result.reason}: ${result.failedWord}';
  }
}
