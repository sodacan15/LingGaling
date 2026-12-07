import 'entities.dart';

/// Resolves parsed clauses against the combination table
/// (design guide section 10).
class Resolver {
  const Resolver();

  TranslationResult resolve(List<ParsedClause> clauses, Lexicon lexicon) {
    final results = <ClauseResult>[];

    for (final clause in clauses) {
      final String key;
      final CombinationRow? row;

      if (clause.predicate != null && clause.body != null) {
        key = '${clause.predicate!.conceptId}+${clause.body!.conceptId}';
        row = _findRow(
          lexicon,
          predicate: clause.predicate!.conceptId,
          body: clause.body!.conceptId,
        );
      } else if (clause.symptom != null) {
        key = clause.symptom!.conceptId;
        row = _findRow(lexicon, symptom: clause.symptom!.conceptId);
      } else {
        // The PDA never emits an empty clause; treat it as unresolvable.
        return const TranslationResult(
            Status.error, 'NO_COMBINATION', null, <ClauseResult>[]);
      }

      // 2. No row.
      if (row == null) {
        return const TranslationResult(
            Status.error, 'NO_COMBINATION', null, <ClauseResult>[]);
      }
      // 3. Blocked idiom.
      if (row.status == 'blocked') {
        return const TranslationResult(
            Status.error, 'BLOCKED_IDIOM', null, <ClauseResult>[]);
      }
      // 4. Row without a confirmed term.
      final term = row.term;
      if (term == null) {
        return const TranslationResult(
            Status.error, 'TERM_PENDING', null, <ClauseResult>[]);
      }

      // 5. Resolved clause: attach negation and severity.
      final negated = clause.modifiers.any((m) => m.tokenClass == 'mn');
      final hasSevere = clause.modifiers.any((m) => m.tokenClass == 'ms');
      final hasMild = clause.modifiers.any((m) => m.tokenClass == 'ml');
      String? severity;
      if (hasSevere) {
        severity = 'severe';
      } else if (hasMild) {
        severity = 'mild';
      }
      // TODO(multiple-severity) [O]: what to do when both are present is open;
      // the default above prefers 'severe'.

      results.add(ClauseResult(key, term, row.mappingType, negated, severity));
    }

    return TranslationResult(Status.accepted, '', null, results);
  }

  CombinationRow? _findRow(
    Lexicon lexicon, {
    String? predicate,
    String? body,
    String? symptom,
  }) {
    for (final row in lexicon.combinations) {
      if (row.predicateConcept == predicate &&
          row.bodyConcept == body &&
          row.symptomConcept == symptom) {
        return row;
      }
    }
    return null;
  }
}
