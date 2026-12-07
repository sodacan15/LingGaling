import 'dart:io';

import 'package:linggaling_engine/linggaling_engine.dart';

/// Loads the seed data straight from the repository's `db/*.sql` files.
///
/// The SQL files are the single source of truth (design guide section 4), so
/// the engine tests read them instead of keeping a second copy in JSON.
/// This deliberately supports only the simple INSERT statements used here.
Lexicon loadSeedLexicon() {
  final root = _repoRoot();
  final inserts = <_Insert>[
    ..._readInserts('${root.path}/db/seed_concepts.sql'),
    ..._readInserts('${root.path}/db/seed_lexicon.sql'),
    ..._readInserts('${root.path}/db/seed_combinations.sql'),
  ];

  final conceptsById = <String, Concept>{};
  for (final insert in inserts.where((insert) => insert.table == 'concept')) {
    final id = insert['concept_id']!;
    conceptsById[id] = Concept(id, insert['token_class']!, insert['term']!);
  }

  final conceptByForm = <String, Concept>{};
  for (final insert
      in inserts.where((insert) => insert.table == 'lexicon_entry')) {
    final form = insert['surface_form']!;
    final concept = conceptsById[insert['concept_id']];
    if (concept == null) {
      throw StateError('lexicon_entry "$form" references an unknown concept');
    }
    conceptByForm[form] = concept;
  }

  final combinations = <CombinationRow>[
    for (final insert
        in inserts.where((insert) => insert.table == 'combination'))
      CombinationRow(
        insert['predicate_concept'],
        insert['body_concept'],
        insert['symptom_concept'],
        insert['status']!,
        insert['term'],
        insert['mapping_type'],
      ),
  ];

  return Lexicon(conceptByForm, combinations);
}

Directory _repoRoot() {
  var directory = Directory.current;
  while (true) {
    if (File('${directory.path}/db/seed_concepts.sql').existsSync()) {
      return directory;
    }
    final parent = directory.parent;
    if (parent.path == directory.path) {
      throw StateError(
        'Could not find db/seed_concepts.sql. Run the tests from the repository.',
      );
    }
    directory = parent;
  }
}

final _insertPattern = RegExp(
  r'INSERT\s+INTO\s+(\w+)\s*\(([^)]*)\)\s*VALUES\s*\((.*)\)',
  caseSensitive: false,
  dotAll: true,
);

List<_Insert> _readInserts(String path) {
  final sql = File(path).readAsStringSync();
  final inserts = <_Insert>[];
  for (final statement in _splitStatements(sql)) {
    final match = _insertPattern.firstMatch(statement);
    if (match == null) {
      throw FormatException('Unsupported SQL statement in $path: $statement');
    }
    final columns =
        match.group(2)!.split(',').map((value) => value.trim()).toList();
    final values = _parseValues(match.group(3)!);
    if (columns.length != values.length) {
      throw FormatException('Column/value count mismatch in $path: $statement');
    }
    inserts.add(_Insert(match.group(1)!.toLowerCase(), columns, values));
  }
  return inserts;
}

/// Splits SQL into statements, ignoring ';' inside string literals and
/// stripping `--` comments (same rules as the app's SQLite repository).
List<String> _splitStatements(String sql) {
  final statements = <String>[];
  final buffer = StringBuffer();
  var inQuotes = false;
  var inComment = false;
  var i = 0;

  void endStatement() {
    final statement = buffer.toString().trim();
    if (statement.isNotEmpty) statements.add(statement);
    buffer.clear();
  }

  while (i < sql.length) {
    final ch = sql[i];
    if (inComment) {
      if (ch == '\n') {
        inComment = false;
        buffer.write(ch);
      }
      i++;
      continue;
    }
    if (inQuotes) {
      buffer.write(ch);
      if (ch == "'") {
        if (i + 1 < sql.length && sql[i + 1] == "'") {
          buffer.write(sql[i + 1]);
          i += 2;
          continue;
        }
        inQuotes = false;
      }
      i++;
      continue;
    }
    if (ch == '-' && i + 1 < sql.length && sql[i + 1] == '-') {
      inComment = true;
      i += 2;
      continue;
    }
    if (ch == "'") {
      inQuotes = true;
      buffer.write(ch);
      i++;
      continue;
    }
    if (ch == ';') {
      endStatement();
      i++;
      continue;
    }
    buffer.write(ch);
    i++;
  }
  endStatement();
  return statements;
}

List<String?> _parseValues(String source) {
  final values = <String?>[];
  final buffer = StringBuffer();
  var inQuotes = false;
  var i = 0;

  void addValue() {
    final raw = buffer.toString().trim();
    buffer.clear();
    values.add(raw.toUpperCase() == 'NULL' ? null : raw);
  }

  while (i < source.length) {
    final ch = source[i];
    if (inQuotes) {
      if (ch == "'") {
        if (i + 1 < source.length && source[i + 1] == "'") {
          buffer.write("'");
          i += 2;
          continue;
        }
        inQuotes = false;
        i++;
        continue;
      }
      buffer.write(ch);
    } else if (ch == "'") {
      inQuotes = true;
    } else if (ch == ',') {
      addValue();
    } else {
      buffer.write(ch);
    }
    i++;
  }
  addValue();
  return values;
}

class _Insert {
  final String table;
  final List<String> columns;
  final List<String?> values;

  const _Insert(this.table, this.columns, this.values);

  String? operator [](String column) {
    final index = columns.indexOf(column);
    return index < 0 ? null : values[index];
  }
}
