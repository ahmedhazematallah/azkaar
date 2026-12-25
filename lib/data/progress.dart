import 'dart:convert';

/// Morning runs from midnight to noon, evening from noon to midnight.
bool isMorningAt(DateTime time) => time.hour < 12;

/// Identifies one morning or evening, e.g. `2026-12-25-evening`.
String periodKey(DateTime time) =>
    '${time.toIso8601String().substring(0, 10)}-'
    '${isMorningAt(time) ? 'morning' : 'evening'}';

/// Reading progress through one list (morning or evening).
class ListProgress {
  final Map<int, int> counts = {};
  final Set<int> done = {};
  int page = 0;

  void clear() {
    counts.clear();
    done.clear();
    page = 0;
  }

  Map<String, dynamic> _toJson() => {
    'counts': counts.map((index, count) => MapEntry('$index', count)),
    'done': done.toList(),
    'page': page,
  };

  static ListProgress _fromJson(Map<String, dynamic> json) {
    final progress = ListProgress();
    (json['counts'] as Map<String, dynamic>).forEach((index, count) {
      progress.counts[int.parse(index)] = count as int;
    });
    progress.done.addAll((json['done'] as List).cast<int>());
    progress.page = json['page'] as int;
    return progress;
  }
}

/// Progress for both lists, valid only during [period].
class AzkarProgress {
  AzkarProgress(this.period);

  final String period;
  ListProgress morning = ListProgress();
  ListProgress evening = ListProgress();

  String encode() => jsonEncode({
    'period': period,
    'morning': morning._toJson(),
    'evening': evening._toJson(),
  });

  /// Restores saved progress, or starts fresh if it is missing, unreadable or
  /// from another period.
  static AzkarProgress decode(String? source, String period) {
    final progress = AzkarProgress(period);
    if (source == null) return progress;
    try {
      final json = jsonDecode(source) as Map<String, dynamic>;
      if (json['period'] != period) return progress;
      final morning = ListProgress._fromJson(json['morning']);
      final evening = ListProgress._fromJson(json['evening']);
      return progress
        ..morning = morning
        ..evening = evening;
    } catch (_) {
      return progress;
    }
  }
}
