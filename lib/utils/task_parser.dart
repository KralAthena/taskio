import '../models/task.dart';

/// Result of parsing natural language quick-add text.
class ParsedTask {
  final String title;
  final DateTime? dueDate;
  final TaskPriority priority;
  final List<String> tags;
  final String? category;

  const ParsedTask({
    required this.title,
    this.dueDate,
    this.priority = TaskPriority.medium,
    this.tags = const [],
    this.category,
  });
}

/// Rule-based parser for quick-add input (no external API).
class TaskParser {
  static final _todayWords = RegExp(
    r'\b(today|bugün|bugun|today)\b',
    caseSensitive: false,
  );
  static final _tomorrowWords = RegExp(
    r'\b(tomorrow|yarın|yarin|tomorrow)\b',
    caseSensitive: false,
  );
  static final _nextWeekWords = RegExp(
    r'\b(next week|gelecek hafta|next week)\b',
    caseSensitive: false,
  );
  static final _highPriorityWords = RegExp(
    r'\b(acil|urgent|important|önemli|high|critical|yüksek)\b',
    caseSensitive: false,
  );
  static final _lowPriorityWords = RegExp(
    r'\b(low|düşük|dusuk|optional|opsiyonel)\b',
    caseSensitive: false,
  );
  static final _tagPattern = RegExp(r'#(\w+)');
  static final _datePattern = RegExp(r'\b(\d{1,2})[./-](\d{1,2})(?:[./-](\d{2,4}))?\b');

  /// Parses quick-add text and returns title + optional dueDate, priority, tags, category.
  static ParsedTask parse(String input) {
    String title = input.trim();
    if (title.isEmpty) {
      return ParsedTask(title: '');
    }

    DateTime? dueDate;
    var priority = TaskPriority.medium;
    final tags = <String>[];
    String? category;

    final lower = title.toLowerCase();

    if (_todayWords.hasMatch(lower)) {
      final now = DateTime.now();
      dueDate = DateTime(now.year, now.month, now.day);
      title = title.replaceAll(_todayWords, '').trim();
    } else if (_tomorrowWords.hasMatch(lower)) {
      final t = DateTime.now().add(const Duration(days: 1));
      dueDate = DateTime(t.year, t.month, t.day);
      title = title.replaceAll(_tomorrowWords, '').trim();
    } else if (_nextWeekWords.hasMatch(lower)) {
      final t = DateTime.now().add(const Duration(days: 7));
      dueDate = DateTime(t.year, t.month, t.day);
      title = title.replaceAll(_nextWeekWords, '').trim();
    }

    final dateMatch = _datePattern.firstMatch(title);
    if (dateMatch != null) {
      var day = int.tryParse(dateMatch.group(1) ?? '');
      var month = int.tryParse(dateMatch.group(2) ?? '');
      var year = dateMatch.group(3) != null ? int.tryParse(dateMatch.group(3)!) : null;
      if (day != null && month != null && day >= 1 && day <= 31 && month >= 1 && month <= 12) {
        final now = DateTime.now();
        year ??= now.year;
        if (year < 100) year += 2000;
        dueDate = DateTime(year, month, day);
        title = title.replaceFirst(dateMatch.group(0)!, '').trim();
      }
    }

    if (_highPriorityWords.hasMatch(lower)) {
      priority = TaskPriority.high;
      title = title.replaceAll(_highPriorityWords, '').trim();
    } else if (_lowPriorityWords.hasMatch(lower)) {
      priority = TaskPriority.low;
      title = title.replaceAll(_lowPriorityWords, '').trim();
    }

    for (final m in _tagPattern.allMatches(title)) {
      tags.add(m.group(1)!);
    }
    title = title.replaceAll(_tagPattern, '').trim();
    title = title.replaceAll(RegExp(r'\s+'), ' ').trim();

    for (final entry in _categoryKeywords.entries) {
      if (lower.contains(entry.key)) {
        category = entry.value;
        break;
      }
    }

    return ParsedTask(
      title: title.isEmpty ? input.trim() : title,
      dueDate: dueDate,
      priority: priority,
      tags: tags,
      category: category,
    );
  }

  static const _categoryKeywords = {
    'work': 'Work',
    'iş': 'Work',
    'is': 'Work',
    'meeting': 'Work',
    'personal': 'Personal',
    'kişisel': 'Personal',
    'health': 'Health',
    'sağlık': 'Health',
    'saglik': 'Health',
    'shopping': 'Personal',
    'alışveriş': 'Personal',
  };
}
