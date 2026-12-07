import 'dart:convert';

import 'models/entities.dart';
import 'translate_pipeline.dart';

/// One row of `evaluation/test_cases.csv` (design guide section 6.3).
class EvaluationCase {
  final String caseId;
  final int round;
  final String narrative;
  final String expectedStatus; // accepted | not_recognized | error
  final List<ExpectedClause> expectedClauses;

  const EvaluationCase(
    this.caseId,
    this.round,
    this.narrative,
    this.expectedStatus,
    this.expectedClauses,
  );
}

/// The expected shape of one resolved clause in `test_cases.csv`.
class ExpectedClause {
  final String? term;
  final String? mappingType;
  final bool negated;
  final String? severity;

  const ExpectedClause({
    this.term,
    this.mappingType,
    this.negated = false,
    this.severity,
  });

  factory ExpectedClause.fromJson(Map<String, dynamic> json) => ExpectedClause(
        term: json['term'] as String?,
        mappingType: json['mapping_type'] as String?,
        negated: json['negated'] as bool? ?? false,
        severity: json['severity'] as String?,
      );
}

/// One evaluated row, written to the results CSV.
class EvaluationResult {
  final EvaluationCase testCase;
  final Status actualStatus;
  final String actualReason;
  final String? failedWord;
  final List<ClauseResult> actualClauses;
  final String clauseMatchTypes;
  final bool passed;

  const EvaluationResult({
    required this.testCase,
    required this.actualStatus,
    required this.actualReason,
    required this.failedWord,
    required this.actualClauses,
    required this.clauseMatchTypes,
    required this.passed,
  });

  /// JSON list of the actual clauses, as written to the results CSV.
  String get actualClausesJson => jsonEncode(<Map<String, Object?>>[
        for (final clause in actualClauses)
          <String, Object?>{
            'key': clause.key,
            'term': clause.term,
            'mapping_type': clause.mappingType,
            'negated': clause.negated,
            'severity': clause.severity,
          },
      ]);
}

/// Runs the test narratives and builds the results CSV (F6).
class EvaluationRunner {
  final Lexicon lexicon;

  const EvaluationRunner(this.lexicon);

  /// Parses `test_cases.csv`.
  ///
  /// Columns: case_id, round (1 to 3), narrative, expected_status,
  /// expected_clauses (JSON list of term, mapping_type, negated, severity).
  List<EvaluationCase> parseCases(String csv) {
    final rows = _parseCsv(csv);
    if (rows.isEmpty) return const <EvaluationCase>[];

    final header = rows.first.map((value) => value.trim()).toList();
    const required = <String>[
      'case_id',
      'round',
      'narrative',
      'expected_status',
      'expected_clauses',
    ];
    for (final column in required) {
      if (!header.contains(column)) {
        throw FormatException('test_cases.csv is missing the "$column" column');
      }
    }
    int indexOf(String column) => header.indexOf(column);

    final cases = <EvaluationCase>[];
    for (final row in rows.skip(1)) {
      if (row.every((value) => value.trim().isEmpty)) continue;
      String cell(String column) {
        final index = indexOf(column);
        return index < row.length ? row[index].trim() : '';
      }

      final rawClauses = cell('expected_clauses');
      final decoded = rawClauses.isEmpty
          ? const <dynamic>[]
          : jsonDecode(rawClauses) as List<dynamic>;
      cases.add(EvaluationCase(
        cell('case_id'),
        int.parse(cell('round')),
        cell('narrative'),
        cell('expected_status').toLowerCase(),
        <ExpectedClause>[
          for (final clause in decoded)
            ExpectedClause.fromJson(clause as Map<String, dynamic>),
        ],
      ));
    }
    return cases;
  }

  /// Runs every case through the pipeline.
  List<EvaluationResult> run(List<EvaluationCase> cases) => <EvaluationResult>[
        for (final testCase in cases) _runCase(testCase),
      ];

  EvaluationResult _runCase(EvaluationCase testCase) {
    final result = translate(testCase.narrative, lexicon);
    final actualStatus = _statusName(result.status);
    final expectedStatus = testCase.expectedStatus.toLowerCase();
    final passed = actualStatus == expectedStatus &&
        (expectedStatus != 'accepted' ||
            _clausesMatch(result.clauses, testCase.expectedClauses));

    return EvaluationResult(
      testCase: testCase,
      actualStatus: result.status,
      actualReason: result.reason,
      failedWord: result.failedWord,
      actualClauses: result.clauses,
      clauseMatchTypes: _matchTypes(result),
      passed: passed,
    );
  }

  /// Results CSV columns: case_id, round, actual_status, actual_reason,
  /// failed_word, actual_clauses, clause_match_types, passed.
  String resultsToCsv(List<EvaluationResult> results) {
    final rows = <List<String>>[
      <String>[
        'case_id',
        'round',
        'actual_status',
        'actual_reason',
        'failed_word',
        'actual_clauses',
        'clause_match_types',
        'passed',
      ],
      for (final result in results)
        <String>[
          result.testCase.caseId,
          '${result.testCase.round}',
          _statusName(result.actualStatus),
          result.actualReason,
          result.failedWord ?? '',
          result.actualClausesJson,
          result.clauseMatchTypes,
          '${result.passed}',
        ],
    ];
    return rows.map((row) => row.map(_escapeCsv).join(',')).join('\n');
  }

  static String _statusName(Status status) => switch (status) {
        Status.accepted => 'accepted',
        Status.notRecognized => 'not_recognized',
        Status.error => 'error',
      };

  static String _matchTypes(TranslationResult result) {
    if (result.status == Status.notRecognized) return 'not_recognized';
    if (result.status == Status.error) return 'error';
    if (result.clauses.isEmpty) return '';
    // TODO(mapping-label) [O]: mapping_type is NULL in the seed data, so a
    // resolved clause is labelled 'pending' until the group assigns
    // exact / synonym / broader.
    return result.clauses
        .map((clause) => clause.mappingType ?? 'pending')
        .join(';');
  }

  static bool _clausesMatch(
    List<ClauseResult> actual,
    List<ExpectedClause> expected,
  ) {
    if (actual.length != expected.length) return false;
    for (var i = 0; i < actual.length; i++) {
      final a = actual[i];
      final e = expected[i];
      if (a.term != e.term ||
          a.mappingType != e.mappingType ||
          a.negated != e.negated ||
          a.severity != e.severity) {
        return false;
      }
    }
    return true;
  }

  static String _escapeCsv(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static List<List<String>> _parseCsv(String input) {
    final rows = <List<String>>[];
    var row = <String>[];
    final field = StringBuffer();
    var inQuotes = false;
    var i = 0;

    void endField() {
      row.add(field.toString());
      field.clear();
    }

    void endRow() {
      endField();
      if (!(row.length == 1 && row.first.isEmpty)) rows.add(row);
      row = <String>[];
    }

    while (i < input.length) {
      final ch = input[i];
      if (inQuotes) {
        if (ch == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            field.write('"');
            i += 2;
            continue;
          }
          inQuotes = false;
          i++;
          continue;
        }
        field.write(ch);
        i++;
        continue;
      }
      if (ch == '"') {
        inQuotes = true;
      } else if (ch == ',') {
        endField();
      } else if (ch == '\n') {
        endRow();
      } else if (ch != '\r') {
        field.write(ch);
      }
      i++;
    }
    if (field.isNotEmpty || row.isNotEmpty) endRow();
    return rows;
  }
}
