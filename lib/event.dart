class Event {
  final int id;
  final String title;

  final DateTime date;
  final int start, end;
  Event(this.id, this.title, this.date, this.start, this.end);
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'start': start,
      'end': end,
    };
  }

  factory Event.fromJson(Map<String, dynamic> data) {
    return Event(
      data['id'],
      data['title'],
      DateTime.parse(data['date']),
      data['start'],
      data['end'],
    );
  }
}

bool validTime(int start, int end) {
  return start >= 0 && end < 1440 && end > start;
}

String clock(int minutes) {
  String hours = (minutes ~/ 60).toString().padLeft(2, '0');
  String rest = (minutes % 60).toString().padLeft(2, '0');
  return '$hours:$rest';
}
