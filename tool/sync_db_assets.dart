import 'dart:io';

/// Copies `db/*.sql` into `app/assets/db/` so Flutter can bundle them.
///
/// The SQL files in `db/` stay the single source of truth; the files under
/// `app/assets/db/` are generated. Run from the repository root:
///
///     dart run tool/sync_db_assets.dart
void main() {
  final source = Directory('db');
  final target = Directory('app/assets/db');

  if (!source.existsSync()) {
    stderr.writeln('Run this from the LingGaling repository root.');
    exitCode = 1;
    return;
  }

  target.createSync(recursive: true);
  final sqlFiles = source
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.sql'));

  for (final file in sqlFiles) {
    final name = file.uri.pathSegments.last;
    file.copySync('${target.path}/$name');
    stdout.writeln('copied $name');
  }
}
