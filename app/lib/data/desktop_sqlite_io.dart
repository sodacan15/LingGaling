import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Desktop SQLite setup.
///
/// Flutter desktop has no native sqflite plugin, so on Linux the FFI
/// implementation (backed by the system `libsqlite3`) is installed as the
/// global `databaseFactory` before the first database is opened. Android and
/// iOS keep their platform plugins.
void initDesktopSqlite() {
  if (defaultTargetPlatform == TargetPlatform.linux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
}

/// Directory that holds the app databases.
///
/// On Linux a stable per-user location is used instead of the FFI default,
/// which resolves against the current working directory and would create a
/// fresh database every time the app is launched from a different folder.
Future<String> databaseDirectory() async {
  if (defaultTargetPlatform == TargetPlatform.linux) {
    final xdgData = Platform.environment['XDG_DATA_HOME'];
    final home = Platform.environment['HOME'];
    final base = (xdgData != null && xdgData.isNotEmpty)
        ? xdgData
        : (home != null && home.isNotEmpty)
            ? p.join(home, '.local', 'share')
            : null;
    if (base == null) return getDatabasesPath();
    final dir = p.join(base, 'linggaling');
    await Directory(dir).create(recursive: true);
    return dir;
  }
  return getDatabasesPath();
}
