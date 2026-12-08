import 'package:flutter/services.dart' show rootBundle;
import 'package:linggaling_engine/linggaling_engine.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'desktop_sqlite.dart'
    if (dart.library.io) 'desktop_sqlite_io.dart';

/// The only file in the app that touches the SQLite plugin.
///
/// At first launch it runs the bundled SQL into on-device SQLite, then reads
/// the rows into memory as a [Lexicon] (F5).
class SqliteLexiconRepository implements LexiconRepository {
  /// The version is part of the file name, so changing the bundled SQL and
  /// bumping this name rebuilds the database [D].
  // TODO(rebuild): replace the manual version with a hash of the bundled SQL.
  static const String databaseName = 'linggaling_v1.db';

  static const List<String> _sqlAssets = <String>[
    'assets/db/schema.sql',
    'assets/db/seed_concepts.sql',
    'assets/db/seed_lexicon.sql',
    'assets/db/seed_combinations.sql',
  ];

  @override
  Future<Lexicon> load() async {
    initDesktopSqlite(); // Linux desktop: no native sqflite plugin, use FFI
    final path = p.join(await databaseDirectory(), databaseName);
    final database = await openDatabase(
      path,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
    );
    await _ensureSeeded(database);
    return _readLexicon(database);
  }

  Future<void> _ensureSeeded(Database database) async {
    final existing = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = 'concept'",
    );
    if (existing.isNotEmpty) return;

    final statements = <String>[];
    for (final asset in _sqlAssets) {
      statements.addAll(_statements(await rootBundle.loadString(asset)));
    }

    await database.transaction((transaction) async {
      for (final statement in statements) {
        await transaction.execute(statement);
      }
    });
  }

  Future<Lexicon> _readLexicon(Database database) async {
    final conceptsById = <String, Concept>{};
    for (final row in await database.query('concept')) {
      final id = row['concept_id'] as String;
      conceptsById[id] = Concept(
        id,
        row['token_class'] as String,
        row['term'] as String,
      );
    }

    final conceptByForm = <String, Concept>{};
    for (final row in await database.query('lexicon_entry')) {
      final concept = conceptsById[row['concept_id']];
      if (concept == null) continue; // foreign keys prevent this
      conceptByForm[row['surface_form'] as String] = concept;
    }

    final combinations = <CombinationRow>[
      for (final row in await database.query('combination'))
        CombinationRow(
          row['predicate_concept'] as String?,
          row['body_concept'] as String?,
          row['symptom_concept'] as String?,
          row['status'] as String,
          row['term'] as String?,
          row['mapping_type'] as String?,
        ),
    ];

    return Lexicon(conceptByForm, combinations);
  }

  /// Splits plain SQL text into statements. Handles ';' inside string
  /// literals and strips `--` comments outside them.
  static List<String> _statements(String sql) {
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
}
