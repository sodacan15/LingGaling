import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/history_entry.dart';

/// Where the translation history is kept.
abstract class HistoryStore {
  Future<List<HistoryEntry>> load();
  Future<void> save(List<HistoryEntry> entries);
}

/// Simple store for tests and for platforms without persistence.
class InMemoryHistoryStore implements HistoryStore {
  List<HistoryEntry> entries = <HistoryEntry>[];

  @override
  Future<List<HistoryEntry>> load() async => List<HistoryEntry>.from(entries);

  @override
  Future<void> save(List<HistoryEntry> entries) async {
    this.entries = List<HistoryEntry>.from(entries);
  }
}

/// Persists the history with shared_preferences (localStorage on web,
/// preferences on Android/iOS).
class SharedPreferencesHistoryStore implements HistoryStore {
  static const String _key = 'translation_history';

  @override
  Future<List<HistoryEntry>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null || raw.isEmpty) return const <HistoryEntry>[];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return <HistoryEntry>[
      for (final item in decoded)
        HistoryEntry.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<void> save(List<HistoryEntry> entries) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key,
      jsonEncode(<Map<String, Object?>>[
        for (final entry in entries) entry.toJson(),
      ]),
    );
  }
}
