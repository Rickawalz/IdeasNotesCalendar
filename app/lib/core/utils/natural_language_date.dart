class NaturalLanguageDate {
  static DateTime nextWeekday(DateTime now, int weekday) {
    final normalizedNow = DateTime(now.year, now.month, now.day);
    final delta = (weekday - normalizedNow.weekday) % 7;
    final daysToAdd = (delta == 0) ? 7 : delta;
    return normalizedNow.add(Duration(days: daysToAdd));
  }

  static DateTime? tryParseDateToken(DateTime now, String token) {
    final lower = token.toLowerCase().trim();
    if (lower == 'today') {
      return DateTime(now.year, now.month, now.day);
    }
    if (lower == 'tomorrow') {
      final t = now.add(const Duration(days: 1));
      return DateTime(t.year, t.month, t.day);
    }

    final weekdays = <String, int>{
      'monday': DateTime.monday,
      'tuesday': DateTime.tuesday,
      'wednesday': DateTime.wednesday,
      'thursday': DateTime.thursday,
      'friday': DateTime.friday,
      'saturday': DateTime.saturday,
      'sunday': DateTime.sunday,
    };
    final weekday = weekdays[lower];
    if (weekday != null) {
      return nextWeekday(now, weekday);
    }

    final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(lower);
    if (iso != null) {
      final y = int.parse(iso.group(1)!);
      final m = int.parse(iso.group(2)!);
      final d = int.parse(iso.group(3)!);
      return DateTime(y, m, d);
    }

    return null;
  }

  static ({int hour, int minute})? tryParseTimeToken(String token) {
    final lower = token.toLowerCase().trim();
    final h24 = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(lower);
    if (h24 != null) {
      final hour = int.parse(h24.group(1)!);
      final minute = int.parse(h24.group(2)!);
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
      return (hour: hour, minute: minute);
    }

    final ampm = RegExp(r'^(\d{1,2})(?::(\d{2}))?\s*(am|pm)$').firstMatch(lower);
    if (ampm != null) {
      var hour = int.parse(ampm.group(1)!);
      final minute = int.parse(ampm.group(2) ?? '0');
      final suffix = ampm.group(3)!;
      if (hour < 1 || hour > 12 || minute < 0 || minute > 59) return null;
      if (suffix == 'pm' && hour != 12) hour += 12;
      if (suffix == 'am' && hour == 12) hour = 0;
      return (hour: hour, minute: minute);
    }

    final plainHour = RegExp(r'^(\d{1,2})$').firstMatch(lower);
    if (plainHour != null) {
      final hour = int.parse(plainHour.group(1)!);
      if (hour < 0 || hour > 23) return null;
      return (hour: hour, minute: 0);
    }

    return null;
  }
}

