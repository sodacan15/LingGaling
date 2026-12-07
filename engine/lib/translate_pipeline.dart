import 'models/entities.dart';
import 'models/moore_dfa.dart';
import 'models/normalizer.dart';
import 'models/pda.dart';
import 'models/resolver.dart';

/// Everything the pipeline produced, for the "How it works" view.
class TranslationTrace {
  final String rawInput;
  final List<String> normalizedWords;
  final List<Token> tokens;
  final List<String> ignoredWords;
  final List<PdaTraceStep> pdaSteps;
  final List<ParsedClause> clauses;
  final String? pdaReason;
  final TranslationResult result;

  const TranslationTrace({
    required this.rawInput,
    required this.normalizedWords,
    required this.tokens,
    required this.ignoredWords,
    required this.pdaSteps,
    required this.clauses,
    required this.pdaReason,
    required this.result,
  });
}

/// Runs the pipeline Normalizer -> Tokenizer -> Moore DFA -> PDA -> Resolver
/// and keeps the intermediate results (design guide sections 5 and 11.1).
///
/// Words outside the lexicon are skipped and reported in
/// [TranslationResult.ignoredWords]; the recognized words are still parsed.
TranslationTrace translateWithTrace(String raw, Lexicon lexicon) {
  final normalizedWords = const Normalizer().normalize(raw, lexicon);
  if (normalizedWords.isEmpty) {
    return TranslationTrace(
      rawInput: raw,
      normalizedWords: const <String>[],
      tokens: const <Token>[],
      ignoredWords: const <String>[],
      pdaSteps: const <PdaTraceStep>[],
      clauses: const <ParsedClause>[],
      pdaReason: null,
      result: const TranslationResult(
        Status.notRecognized,
        'EMPTY_INPUT',
        null,
        <ClauseResult>[],
      ),
    );
  }

  final (tokens, ignoredWords) = MooreDfa(lexicon).run(normalizedWords);
  if (tokens.isEmpty) {
    // Nothing at all was recognized: keep the UNKNOWN_WORD result.
    return TranslationTrace(
      rawInput: raw,
      normalizedWords: normalizedWords,
      tokens: tokens,
      ignoredWords: ignoredWords,
      pdaSteps: const <PdaTraceStep>[],
      clauses: const <ParsedClause>[],
      pdaReason: null,
      result: TranslationResult(
        Status.notRecognized,
        'UNKNOWN_WORD',
        ignoredWords.first,
        const <ClauseResult>[],
        ignoredWords: ignoredWords,
      ),
    );
  }

  final pdaSteps = <PdaTraceStep>[];
  final (clauses, reason) = const Pda().parse(tokens, trace: pdaSteps);
  if (reason != null) {
    return TranslationTrace(
      rawInput: raw,
      normalizedWords: normalizedWords,
      tokens: tokens,
      ignoredWords: ignoredWords,
      pdaSteps: pdaSteps,
      clauses: clauses,
      pdaReason: reason,
      result: TranslationResult(
        Status.notRecognized,
        reason,
        null,
        const <ClauseResult>[],
        recognizedTokens: tokens,
        ignoredWords: ignoredWords,
      ),
    );
  }

  final resolved = const Resolver().resolve(clauses, lexicon);
  return TranslationTrace(
    rawInput: raw,
    normalizedWords: normalizedWords,
    tokens: tokens,
    ignoredWords: ignoredWords,
    pdaSteps: pdaSteps,
    clauses: clauses,
    pdaReason: null,
    result: TranslationResult(
      resolved.status,
      resolved.reason,
      resolved.failedWord,
      resolved.clauses,
      recognizedTokens: tokens,
      ignoredWords: ignoredWords,
    ),
  );
}

/// Runs the pipeline and returns only the final result.
TranslationResult translate(String raw, Lexicon lexicon) =>
    translateWithTrace(raw, lexicon).result;
