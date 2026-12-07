import 'package:linggaling_engine/linggaling_engine.dart';
import 'package:test/test.dart';

import 'support/seed_loader.dart';

void main() {
  late Lexicon lexicon;

  setUpAll(() {
    lexicon = loadSeedLexicon();
  });

  List<Token> tokensFor(String input) {
    final words = const Normalizer().normalize(input, lexicon);
    final (tokens, skippedWords) = MooreDfa(lexicon).run(words);
    expect(skippedWords, isEmpty,
        reason: 'unexpected unknown words: $skippedWords');
    return tokens;
  }

  test('accepts the worked example (9.6)', () {
    final tokens = tokensFor('Awan ti gurigor, ngem nakaro a sakit ti ulok');
    final (clauses, reason) = const Pda().parse(tokens);

    expect(reason, isNull);
    expect(clauses, hasLength(2));

    final fever = clauses[0];
    expect(fever.symptom?.conceptId, 'qFEVER');
    expect(fever.modifiers.map((m) => m.tokenClass), contains('mn'));

    final pain = clauses[1];
    expect(pain.predicate?.conceptId, 'qPAIN');
    expect(pain.body?.conceptId, 'qHEAD');
    expect(pain.modifiers.map((m) => m.tokenClass), contains('ms'));
  });

  test('rejects a body part with no pending predicate', () {
    final (clauses, reason) = const Pda().parse(tokensFor('ulo'));
    expect(clauses, isEmpty);
    expect(reason, 'INVALID_STRUCTURE');
  });

  test('rejects a predicate with no body part', () {
    final (_, reason) = const Pda().parse(tokensFor('nakakaro a sakit'));
    expect(reason, 'INVALID_STRUCTURE');
  });

  test('rejects a symptom while a predicate is pending', () {
    final (_, reason) = const Pda().parse(tokensFor('sakit ti gurigor'));
    expect(reason, 'INVALID_STRUCTURE');
  });

  test('rejects and/but while modifiers are stacked', () {
    final (_, reason) = const Pda().parse(tokensFor('nakaro ken gurigor'));
    expect(reason, 'INVALID_STRUCTURE');
  });

  test('rejects a conjunction before any clause', () {
    final (_, reason) = const Pda().parse(tokensFor('ken gurigor'));
    expect(reason, 'INVALID_STRUCTURE');
  });

  test('rejects two symptoms in a row', () {
    final (_, reason) = const Pda().parse(tokensFor('gurigor uyek'));
    expect(reason, 'INVALID_STRUCTURE');
  });

  test('rejects empty input', () {
    final (_, reason) = const Pda().parse(const <Token>[]);
    expect(reason, 'EMPTY_INPUT');
  });

  test('records a trace of the transitions', () {
    final trace = <PdaTraceStep>[];
    final (clauses, reason) =
        const Pda().parse(tokensFor('awan ti gurigor'), trace: trace);

    expect(reason, isNull);
    expect(clauses, hasLength(1));
    expect(trace, isNotEmpty);
    expect(
      trace.map((step) => step.rule),
      containsAll(<String>['R1', 'R3', 'R5', 'R6', 'R9']),
    );
    expect(trace.last.rule, 'R9');
    expect(trace.last.stack, <String>['Z0']);
  });
}
