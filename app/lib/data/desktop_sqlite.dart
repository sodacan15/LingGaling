/// Default SQLite setup: the platform plugin (Android/iOS/macOS) already
/// provides `getDatabasesPath()`, so nothing else has to be initialised.
///
/// This is the file used when `dart.library.io` is unavailable (the web
/// build); `desktop_sqlite_io.dart` replaces it everywhere else.
void initDesktopSqlite() {}

/// Directory that holds the app databases (web fallback, never called:
/// `main.dart` loads the embedded seed on web instead of SQLite).
Future<String> databaseDirectory() =>
    throw UnsupportedError('SQLite is not available on the web');
