import 'dart:io';

import 'package:linggaling_engine/linggaling_engine.dart';
import 'package:test/test.dart';

import 'support/seed_loader.dart';

void main() {
  test('runs the seed evaluation cases and writes a results CSV', () {
    final lexicon = loadSeedLexicon();
    final casesFile = File('../evaluation/test_cases.csv');
    expect(casesFile.existsSync(), isTrue,
        reason: 'expected evaluation/test_cases.csv next to engine/');

    final runner = EvaluationRunner(lexicon);
    final cases = runner.parseCases(casesFile.readAsStringSync());
    final results = runner.run(cases);

    final resultsDir = Directory('../evaluation/results');
    if (!resultsDir.existsSync()) resultsDir.createSync(recursive: true);
    final stamp =
        DateTime.now().toIso8601String().replaceAll(RegExp(r'[:.]'), '-');
    final resultsFile = File('${resultsDir.path}/results_$stamp.csv');
    resultsFile.writeAsStringSync(runner.resultsToCsv(results));
    expect(resultsFile.existsSync(), isTrue);

    // Cases whose expected values are settled by the design guide.
    for (final id in <String>[
      'C01',
      'C02',
      'C03',
      'C04',
      'C05',
      'C06',
      'C07',
      'C08',
      'C09',
      'C10',
      'C11',
      'C13',
      'C14',
      'C15',
      'C16',
      'C17',
      'C18',
      'C19',
      'C20',
      'C21',
      'C22',
      'C23',
      'C24',
      'C25',
      'C26',
      'C27',
      'C28',
      'C29',
      'C30',
      'C31',
      'C32',
      'C33',
      'C34',
      'C35',
      'C36',
      'C37',
      'C38',
      'C39',
      'C40',
    ]) {
      final result = results.firstWhere((r) => r.testCase.caseId == id);
      expect(
        result.passed,
        isTrue,
        reason: '$id: ${result.actualStatus}/${result.actualReason}',
      );
    }

    // C12 depends on the open slash rule [O]; it is reported but not asserted.
  });
}
