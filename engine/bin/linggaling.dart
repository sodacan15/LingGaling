import 'dart:io';

import 'package:linggaling_engine/linggaling_engine.dart';

import 'seed_data.g.dart';

/// Standalone command-line version of LingGaling.
///
/// With arguments it translates them once and exits; with no arguments it
/// reads lines interactively. Build with:
///
///     dart compile exe bin/linggaling.dart -o LingGaling.exe   (Windows)
///     tool/build_cli_linux.sh                                   (Linux)
void main(List<String> args) {
  final lexicon = buildSeedLexicon();

  if (args.isNotEmpty) {
    _printResult(translate(args.join(' '), lexicon));
    return;
  }

  stdout.writeln(
    'LingGaling - Ilocano fever-symptom translator '
    '(feasibility prototype, not a clinical tool).',
  );
  stdout.writeln("Type Ilocano text and press Enter. Type 'exit' to quit.");
  stdout.writeln();

  while (true) {
    stdout.write('> ');
    final line = stdin.readLineSync();
    if (line == null) break; // stdin closed
    final input = line.trim();
    if (input.isEmpty) continue;
    final command = input.toLowerCase();
    if (command == 'exit' || command == 'quit') break;

    _printResult(translate(input, lexicon));
    stdout.writeln();
  }
}

void _printResult(TranslationResult result) {
  if (result.status == Status.accepted) {
    for (final clause in result.clauses) {
      final details = <String>[
        if (clause.mappingType != null) 'mapping: ${clause.mappingType}',
        if (clause.negated) 'negated',
        if (clause.severity != null) 'severity: ${clause.severity}',
      ];
      final suffix = details.isEmpty ? '' : ' (${details.join(', ')})';
      stdout.writeln(
        'ACCEPTED: ${clause.term ?? 'TERM PENDING'}$suffix [${clause.key}]',
      );
    }
  } else if (result.status == Status.notRecognized) {
    final failed = result.failedWord;
    stdout.writeln(
      'NOT RECOGNIZED: ${result.reason}${failed == null ? '' : ' ($failed)'}',
    );
    _printRecognizedWords(result);
  } else {
    stdout.writeln('ERROR: ${result.reason}');
    _printRecognizedWords(result);
  }

  if (result.ignoredWords.isNotEmpty) {
    stdout.writeln('Ignored: ${result.ignoredWords.join(', ')}');
  }
}

void _printRecognizedWords(TranslationResult result) {
  final meaningful = result.recognizedTokens
      .where((token) =>
          token.tokenClass != 'f' &&
          token.tokenClass != 'c' &&
          token.tokenClass != 'x')
      .toList();
  if (meaningful.isEmpty) return;
  stdout.writeln(
    'Recognized: ${meaningful.map((token) => '${token.word} (${token.term})').join(', ')}',
  );
}
