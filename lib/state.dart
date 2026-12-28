import 'package:flutter/material.dart';

import 'event.dart';
import 'event_repository.dart';

class CalendarLogic {
  final repository = EventRepository();
  DateTime get selected => repository.selected;

  void select(DateTime date) {
    repository.selected = DateUtils.dateOnly(date);
    repository.persist();
  }

  void shift(int months) {
    select(DateTime(selected.year, selected.month + months, 1));
  }

  void save(Event event) {
    repository.selected = event.date;
    repository.save(event);
  }
}
