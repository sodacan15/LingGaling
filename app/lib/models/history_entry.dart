/// One saved translation input in the history.
class HistoryEntry {
  final String input;
  final DateTime timestamp;

  /// Short result summary, e.g. "fever, cephalalgia" or "UNKNOWN_WORD: ubing".
  final String summary;

  const HistoryEntry({
    required this.input,
    required this.timestamp,
    required this.summary,
  });

  factory HistoryEntry.fromJson(Map<String, dynamic> json) => HistoryEntry(
        input: json['input'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        summary: json['summary'] as String? ?? '',
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'input': input,
        'timestamp': timestamp.toIso8601String(),
        'summary': summary,
      };
}
