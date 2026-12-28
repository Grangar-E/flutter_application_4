import 'storage.dart';

import 'package:flutter/material.dart';

import 'event.dart';

class EventRepository {
  final Map<int, Event> _data = {};

  DateTime selected = DateUtils.dateOnly(DateTime.now());
  EventRepository() {
    try {
      final data = Storage.read();
      if (data == null) return;
      selected = DateTime.parse(data['selected']);
      for (final row in data['items']) {
        final item = Event.fromJson(row);
        _data[item.id] = item;
      }
    } catch (e) {
      Storage.error = 'Не удалось прочитать сохранённые записи';
    }
  }

  void persist() {
    Storage.write({
      'selected': selected.toIso8601String(),
      'items': [for (final item in _data.values) item.toJson()],
    });
  }

  void save(Event item) {
    _data[item.id] = item;
    persist();
  }

  void remove(Event item) {
    _data.remove(item.id);
    persist();
  }

  List<Event> day(DateTime date) {
    List<Event> events = [];
    for (final event in _data.values) {
      if (DateUtils.isSameDay(event.date, date)) {
        events.add(event);
      }
    }
    events.sort((a, b) => a.start.compareTo(b.start));
    return events;
  }
}
