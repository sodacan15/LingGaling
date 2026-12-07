import 'entities.dart';

/// One PDA transition, recorded for the "How it works" view.
class PdaTraceStep {
  final String? word; // null for an epsilon move
  final String tokenClass; // '' when there is no token
  final String rule; // R1..R9, or 'reject'
  final String description;
  final String fromState; // q0, q1
  final String toState; // q0, q1, q2, or '-' on reject
  final List<String> stack; // token classes, top first, 'Z0' last

  const PdaTraceStep({
    required this.word,
    required this.tokenClass,
    required this.rule,
    required this.description,
    required this.fromState,
    required this.toState,
    required this.stack,
  });
}

/// Pushdown automaton for phrase structure (design guide section 9).
///
/// Ilocano is predicate-first, so modifiers and predicates arrive before the
/// body part or symptom they describe and wait on the stack. The stack also
/// ends negation at a clause boundary.
///
/// States: q0 READ, q1 CLOSE, q2 ACCEPT. Rules R1-R9 are noted inline.
class Pda {
  const Pda();

  /// Returns the parsed clauses and a reason code (null when accepted).
  ///
  /// Pass [trace] to record every transition for a step-by-step view.
  (List<ParsedClause> clauses, String? reason) parse(
    List<Token> tokens, {
    List<PdaTraceStep>? trace,
  }) {
    if (tokens.isEmpty) {
      return (const <ParsedClause>[], 'EMPTY_INPUT');
    }

    final stack = <Token>[];
    final clauses = <ParsedClause>[];
    Token? predicate;
    Token? body;
    Token? symptom;
    var modifiers = <Token>[];
    var reading = true; // true = q0 READ, false = q1 CLOSE
    var index = 0;

    void record(
      Token? token,
      String rule,
      String description,
      String fromState,
      String toState,
    ) {
      trace?.add(PdaTraceStep(
        word: token?.word,
        tokenClass: token?.tokenClass ?? '',
        rule: rule,
        description: description,
        fromState: fromState,
        toState: toState,
        stack: <String>[
          for (final entry in stack.reversed) entry.tokenClass,
          'Z0',
        ],
      ));
    }

    while (true) {
      if (reading) {
        if (index >= tokens.length) {
          // End of input in q0: a pending predicate or modifier rejects.
          record(null, 'reject', 'pending items at end of input', 'q0', '-');
          return (clauses, 'INVALID_STRUCTURE');
        }
        final token = tokens[index];
        final tokenClass = token.tokenClass;

        if (tokenClass == 'mn' || tokenClass == 'ms' || tokenClass == 'ml') {
          stack.add(token); // R1
          record(token, 'R1', 'push modifier', 'q0', 'q0');
          index++;
        } else if (tokenClass == 'p') {
          stack.add(token); // R2
          record(token, 'R2', 'push predicate', 'q0', 'q0');
          index++;
        } else if (tokenClass == 'f') {
          record(token, 'R3', 'ignore function word', 'q0', 'q0');
          index++; // R3
        } else if (tokenClass == 'b') {
          if (stack.isEmpty || stack.last.tokenClass != 'p') {
            // Body part with no pending predicate on top.
            record(token, 'reject', 'body part with no predicate', 'q0', '-');
            return (clauses, 'INVALID_STRUCTURE');
          }
          predicate = stack.removeLast(); // R4
          body = token;
          record(token, 'R4', 'compose term', 'q0', 'q1');
          index++;
          reading = false;
        } else if (tokenClass == 's') {
          symptom = token; // R5
          record(token, 'R5', 'record symptom', 'q0', 'q1');
          index++;
          reading = false;
        } else {
          record(token, 'reject', 'no rule from q0', 'q0', '-');
          return (clauses, 'INVALID_STRUCTURE');
        }
      } else {
        // q1 CLOSE. R6: pop every modifier on top and attach it to the clause.
        while (stack.isNotEmpty && _isModifier(stack.last)) {
          final modifier = stack.removeLast();
          modifiers.add(modifier);
          record(modifier, 'R6', 'attach modifier', 'q1', 'q1');
        }

        if (index < tokens.length) {
          final token = tokens[index];
          if (token.tokenClass == 'f') {
            record(token, 'R3', 'ignore function word', 'q1', 'q1');
            index++; // function words are skipped everywhere
            continue;
          }
          if ((token.tokenClass == 'c' || token.tokenClass == 'x') &&
              stack.isEmpty) {
            // R7 / R8: 'and' / 'but' start a new clause when the stack is clear.
            record(
              token,
              token.tokenClass == 'c' ? 'R7' : 'R8',
              token.tokenClass == 'c'
                  ? 'start new clause (and)'
                  : 'start new clause (but)',
              'q1',
              'q0',
            );
            clauses.add(_clause(predicate, body, symptom, modifiers));
            predicate = null;
            body = null;
            symptom = null;
            modifiers = <Token>[];
            reading = true;
            index++;
            continue;
          }
          // Modifiers stacked at a conjunction, another symptom in a row,
          // or any other token with no rule from q1.
          record(token, 'reject', 'no rule from q1', 'q1', '-');
          return (clauses, 'INVALID_STRUCTURE');
        }

        if (stack.isNotEmpty) {
          // R9 needs Z0: a pending predicate rejects (e.g. nakakaro a sakit).
          record(
              null, 'reject', 'stack is not empty at end of input', 'q1', '-');
          return (clauses, 'INVALID_STRUCTURE');
        }

        clauses.add(_clause(predicate, body, symptom, modifiers));
        record(null, 'R9', 'accept', 'q1', 'q2');
        return (clauses, null); // R9: end of input with a clear stack -> q2
      }
    }
  }

  static bool _isModifier(Token token) =>
      token.tokenClass == 'mn' ||
      token.tokenClass == 'ms' ||
      token.tokenClass == 'ml';

  static ParsedClause _clause(
    Token? predicate,
    Token? body,
    Token? symptom,
    List<Token> modifiers,
  ) =>
      ParsedClause(
        predicate: predicate,
        body: body,
        symptom: symptom,
        modifiers: List<Token>.unmodifiable(modifiers),
      );
}
