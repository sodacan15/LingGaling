import 'entities.dart';

/// Moore DFA over words (design guide section 8).
///
/// Every state has the same transitions, so the DFA is implemented as a
/// dictionary lookup from normalized word to (state, class, term).
class MooreDfa {
  final Map<String, Concept> _byForm;

  /// Builds the word -> state lookup once.
  MooreDfa(Lexicon lexicon) : _byForm = lexicon.conceptByForm;

  /// Returns the tokens and the words that are not in the lexicon.
  ///
  /// Unknown words are skipped instead of rejecting the whole input. The
  /// guide left this open (`[O]`, section 14: reject or skip and log); the
  /// user asked for skip-and-show.
  (List<Token> tokens, List<String> skippedWords) run(List<String> words) {
    final tokens = <Token>[];
    final skipped = <String>[];
    for (final word in words) {
      final concept = _byForm[word];
      if (concept == null) {
        skipped.add(word);
        continue;
      }
      tokens.add(
          Token(word, concept.conceptId, concept.tokenClass, concept.term));
    }
    return (tokens, skipped);
  }
}
