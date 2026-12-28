import 'storage.dart';

import 'package:flutter/material.dart';

import 'event.dart';

import 'state.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final CalendarLogic logic = CalendarLogic();
  DateTime get selected => logic.selected;

  Future<void> pickYear() async {
    final year = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Выберите год'),
        content: SizedBox(
          width: 300,
          height: 300,
          child: YearPicker(
            firstDate: DateTime(1),
            lastDate: DateTime(9999, 12, 31),
            selectedDate: selected,
            onChanged: (date) => Navigator.pop(context, date.year),
          ),
        ),
      ),
    );
    if (year == null || !mounted) return;
    final lastDay = DateUtils.getDaysInMonth(year, selected.month);
    final day = selected.day > lastDay ? lastDay : selected.day;
    setState(() {
      logic.select(DateTime(year, selected.month, day));
    });
  }

  Widget dayCell(DateTime d, ColorScheme s) {
    final active = d == selected;
    final marks = logic.repository.day(d).isNotEmpty;
    return InkWell(
      onTap: () {
        setState(() {
          logic.select(d);
        });
      },
      child: Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: active ? s.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: DateUtils.isSameDay(d, DateTime.now())
              ? Border.all(color: s.primary)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(
                child: Text(
                  d.day.toString(),
                  style: TextStyle(color: active ? s.onPrimary : s.onSurface),
                ),
              ),
            ),
            SizedBox(
              height: 9,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (marks)
                    Padding(
                      padding: const EdgeInsets.all(1),
                      child: CircleAvatar(
                        radius: 3,
                        backgroundColor: active ? s.onPrimary : s.primary,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> edit([Event? old]) async {
    final result = await Navigator.push<Event>(
      context,
      MaterialPageRoute(builder: (_) => EventForm(old, old?.date ?? selected)),
    );
    if (result != null && mounted) {
      setState(() {
        logic.save(result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = logic.repository.day(selected);
    final y = selected.year, m = selected.month;
    final offset = DateTime(y, m).weekday - 1;
    final local = MaterialLocalizations.of(context);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(),
        icon: const Icon(Icons.add),
        label: const Text('Событие'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 100),
              children: [
                if (Storage.error != null)
                  Text(
                    Storage.error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                Text(
                  'Календарь',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Назад на месяц',
                      onPressed: () {
                        setState(() {
                          logic.shift(-1);
                        });
                      },
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: pickYear,
                        child: Text(
                          local.formatMonthYear(selected),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Вперёд на месяц',
                      onPressed: () {
                        setState(() {
                          logic.shift(1);
                        });
                      },
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                GridView.count(
                  crossAxisCount: 7,
                  mainAxisExtent: 52,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final d in ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'])
                      Center(child: Text(d)),
                    for (int i = 0; i < offset; i++) const SizedBox(),
                    for (int i = 1; i <= DateUtils.getDaysInMonth(y, m); i++)
                      dayCell(DateTime(y, m, i), scheme),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        local.formatMediumDate(selected),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      children: [
                        Icon(
                          Icons.event_available,
                          size: 42,
                          color: scheme.primary,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'На этот день событий нет',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                for (final item in items)
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      onTap: () => edit(item),
                      leading: const Icon(Icons.schedule),
                      title: Text(item.title),
                      subtitle: Text(
                        '${clock(item.start)} – ${clock(item.end)}',
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: IconButton(
                        tooltip: 'Удалить',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          setState(() {
                            logic.repository.remove(item);
                          });
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.clearSnackBars();
                          messenger.showSnackBar(
                            SnackBar(
                              content: const Text('Запись удалена'),
                              action: SnackBarAction(
                                label: 'Вернуть',
                                onPressed: () {
                                  if (mounted) {
                                    setState(() {
                                      logic.save(item);
                                    });
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EventForm extends StatefulWidget {
  final Event? old;
  final DateTime date;
  const EventForm(this.old, this.date, {super.key});
  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final form = GlobalKey<FormState>();
  late String title = widget.old?.title ?? '';
  late DateTime date = widget.date;
  late int start = widget.old?.start ?? 540, end = widget.old?.end ?? 600;
  Future<void> pick(bool first) async {
    final v = first ? start : end;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: v ~/ 60, minute: v % 60),
    );
    if (t != null && mounted) {
      setState(() {
        final value = t.hour * 60 + t.minute;
        if (first) {
          start = value;
        } else {
          end = value;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.old == null ? 'Новое событие' : 'Редактирование'),
      ),
      body: SafeArea(
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                initialValue: title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Название'),
                onChanged: (v) => title = v,
                validator: (text) {
                  if (text == null || text.trim().isEmpty) {
                    return 'Введите название';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: Text(
                  MaterialLocalizations.of(context).formatFullDate(date),
                ),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime(1),
                    lastDate: DateTime(9999, 12, 31),
                  );
                  if (d != null && mounted) {
                    setState(() => date = d);
                  }
                },
              ),
              ListTile(
                title: const Text('Начало'),
                trailing: Text(clock(start)),
                onTap: () => pick(true),
              ),
              ListTile(
                title: const Text('Окончание'),
                trailing: Text(clock(end)),
                onTap: () => pick(false),
              ),
              if (!validTime(start, end))
                Text(
                  'Окончание должно быть позже начала в тот же день',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 26),
              FilledButton(
                onPressed: () {
                  if (!form.currentState!.validate()) return;
                  if (!validTime(start, end)) return;
                  Navigator.pop(
                    context,
                    Event(
                      widget.old?.id ?? DateTime.now().microsecondsSinceEpoch,
                      title.trim(),
                      date,
                      start,
                      end,
                    ),
                  );
                },
                child: const Text('Сохранить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
