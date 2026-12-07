import 'dart:io';

import '../test/support/seed_loader.dart';

/// Generates `bin/seed_data.g.dart` from the repository's `db/*.sql` files.
///
/// The SQL stays the single source of truth; this embedded copy exists only so
/// the standalone CLI executable can ship as one file. Run from `engine/`:
///
///     dart run tool/generate_seed.dart
void main() {
  final lexicon = loadSeedLexicon();
  final buffer = StringBuffer();

  buffer.writeln('// GENERATED FILE - do not edit.');
  buffer
      .writeln('// Source: db/*.sql, via `dart run tool/generate_seed.dart`.');
  buffer.writeln('//');
  buffer.writeln('// Embedded seed lexicon for the standalone CLI executable.');
  buffer.writeln("import 'package:linggaling_engine/linggaling_engine.dart';");
  buffer.writeln();
  buffer.writeln('Lexicon buildSeedLexicon() {');
  buffer.writeln('  return Lexicon(');
  buffer.writeln('    <String, Concept>{');
  for (final entry in lexicon.conceptByForm.entries) {
    final concept = entry.value;
    buffer.writeln(
      "      '${_escape(entry.key)}': Concept("
      "'${_escape(concept.conceptId)}', "
      "'${_escape(concept.tokenClass)}', "
      "'${_escape(concept.term)}'),",
    );
  }
  buffer.writeln('    },');
  buffer.writeln('    <CombinationRow>[');
  for (final row in lexicon.combinations) {
    buffer.writeln(
      '      CombinationRow('
      '${_literal(row.predicateConcept)}, '
      '${_literal(row.bodyConcept)}, '
      '${_literal(row.symptomConcept)}, '
      '${_literal(row.status)}, '
      '${_literal(row.term)}, '
      '${_literal(row.mappingType)}),',
    );
  }
  buffer.writeln('    ],');
  buffer.writeln('  );');
  buffer.writeln('}');

  File('bin/seed_data.g.dart').writeAsStringSync(buffer.toString());
  File('../app/lib/data/seed_data.g.dart').writeAsStringSync(buffer.toString());
  stdout.writeln(
    'Wrote bin/seed_data.g.dart and ../app/lib/data/seed_data.g.dart '
    '(${lexicon.conceptByForm.length} forms, '
    '${lexicon.combinations.length} combinations).',
  );
}

String _literal(String? value) =>
    value == null ? 'null' : "'${_escape(value)}'";

String _escape(String value) => value
    .replaceAll(r'\', r'\\')
    .replaceAll("'", r"\'")
    .replaceAll(r'$', r'\$');
