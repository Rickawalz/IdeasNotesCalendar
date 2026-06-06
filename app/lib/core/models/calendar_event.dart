class CalendarEvent {
  final String id;
  final String title;
  final String? details;
  final DateTime startAt;
  final DateTime endAt;
  final DateTime? remindAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.startAt,
    required this.endAt,
    required this.createdAt,
    required this.updatedAt,
    this.details,
    this.remindAt,
  });

  CalendarEvent copyWith({
    String? id,
    String? title,
    String? details,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? remindAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      details: details ?? this.details,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      remindAt: remindAt ?? this.remindAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

