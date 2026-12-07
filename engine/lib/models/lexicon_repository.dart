import 'entities.dart';

/// Interface only. The SQLite implementation lives in the app package
/// (`app/lib/data/sqlite_lexicon_repository.dart`).
abstract class LexiconRepository {
  Future<Lexicon> load();
}
