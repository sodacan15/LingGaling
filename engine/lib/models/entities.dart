/// Runtime entities (design guide section 6.2).
library;

class Concept {
  final String conceptId;
  final String tokenClass; // b p s mn ms ml f c x
  final String term;

  const Concept(this.conceptId, this.tokenClass, this.term);

  @override
  String toString() => 'Concept($conceptId, $tokenClass, $term)';
}

class CombinationRow {
  final String? predicateConcept;
  final String? bodyConcept;
  final String? symptomConcept;
  final String status; // term | blocked
  final String? term; // null until the group confirms it
  final String? mappingType; // exact | synonym | broader | null

  const CombinationRow(
    this.predicateConcept,
    this.bodyConcept,
    this.symptomConcept,
    this.status,
    this.term,
    this.mappingType,
  );

  @override
  String toString() => 'CombinationRow($predicateConcept + $bodyConcept / '
      '$symptomConcept -> $status, term: $term, mapping: $mappingType)';
}

/// In-memory copy of the database.
class Lexicon {
  /// Normalized surface form -> concept.
  final Map<String, Concept> conceptByForm;
  final List<CombinationRow> combinations;

  const Lexicon(this.conceptByForm, this.combinations);
}

/// One DFA output.
class Token {
  final String word;
  final String conceptId;
  final String tokenClass; // b p s mn ms ml f c x
  final String term;

  const Token(this.word, this.conceptId, this.tokenClass, this.term);

  @override
  String toString() => 'Token($word -> $conceptId/$tokenClass)';
}

/// One PDA output.
class ParsedClause {
  final Token? predicate;
  final Token? body;
  final Token? symptom;
  final List<Token> modifiers;

  const ParsedClause({
    this.predicate,
    this.body,
    this.symptom,
    this.modifiers = const <Token>[],
  });
}

/// One resolved clause.
class ClauseResult {
  final String key; // e.g. 'qPAIN+qHEAD' or 'qFEVER'
  final String? term;
  final String? mappingType; // exact | synonym | broader | null
  final bool negated;
  final String? severity; // 'severe' | 'mild' | null

  const ClauseResult(
      this.key, this.term, this.mappingType, this.negated, this.severity);

  @override
  String toString() => 'ClauseResult($key, term: $term, mapping: $mappingType, '
      'negated: $negated, severity: $severity)';
}

enum Status { accepted, notRecognized, error }

/// Shown as ACCEPTED, NOT RECOGNIZED, ERROR.
class TranslationResult {
  final Status status;

  /// Code from section 11.3; empty string when accepted.
  final String reason;
  final String? failedWord;
  final List<ClauseResult> clauses;

  /// Tokens the DFA recognized, in input order. Used as a fallback display
  /// when the structure does not parse.
  final List<Token> recognizedTokens;

  /// Words the DFA skipped because they are not in the lexicon.
  final List<String> ignoredWords;

  const TranslationResult(
    this.status,
    this.reason,
    this.failedWord,
    this.clauses, {
    this.recognizedTokens = const <Token>[],
    this.ignoredWords = const <String>[],
  });

  @override
  String toString() => 'TranslationResult($status, $reason, '
      'failed: $failedWord, clauses: $clauses, ignored: $ignoredWords)';
}
