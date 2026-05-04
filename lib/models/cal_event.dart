import 'package:flutter/material.dart';

class CalEvent {
  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String category;
  final String? note;

  const CalEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.category,
    this.note,
  });

  bool get isAllDay =>
      start.hour == 0 && start.minute == 0 &&
      end.hour == 0 && end.minute == 0;

  Duration get duration => end.difference(start);

  String get timeLabel {
    if (isAllDay) return 'all day';
    final sh = start.hour.toString().padLeft(2, '0');
    final sm = start.minute.toString().padLeft(2, '0');
    final eh = end.hour.toString().padLeft(2, '0');
    final em = end.minute.toString().padLeft(2, '0');
    return '$sh:$sm – $eh:$em';
  }
}

// Mock data for week 1
class MockEvents {
  static List<CalEvent> forMonth(int year, int month) {
    final base = DateTime(year, month);
    return [
      CalEvent(
        id: '1',
        title: 'STMS lecture',
        start: DateTime(base.year, base.month, 2, 9, 0),
        end: DateTime(base.year, base.month, 2, 11, 0),
        category: 'universidad',
      ),
      CalEvent(
        id: '2',
        title: 'HiWi — PySide6',
        start: DateTime(base.year, base.month, 3, 9, 0),
        end: DateTime(base.year, base.month, 3, 13, 0),
        category: 'trabajo',
      ),
      CalEvent(
        id: '3',
        title: 'run 8k',
        start: DateTime(base.year, base.month, 4, 7, 0),
        end: DateTime(base.year, base.month, 4, 8, 0),
        category: 'ejercicio',
      ),
      CalEvent(
        id: '4',
        title: 'Applied Bioinfo',
        start: DateTime(base.year, base.month, 5, 9, 0),
        end: DateTime(base.year, base.month, 5, 11, 0),
        category: 'universidad',
      ),
      CalEvent(
        id: '5',
        title: 'Entrega lab',
        start: DateTime(base.year, base.month, 12, 0, 0),
        end: DateTime(base.year, base.month, 12, 0, 0),
        category: 'deadline',
      ),
      CalEvent(
        id: '6',
        title: 'HiWi — GUI',
        start: DateTime(base.year, base.month, 10, 9, 0),
        end: DateTime(base.year, base.month, 10, 13, 0),
        category: 'trabajo',
      ),
      CalEvent(
        id: '7',
        title: 'Seminario',
        start: DateTime(base.year, base.month, 11, 11, 0),
        end: DateTime(base.year, base.month, 11, 12, 30),
        category: 'universidad',
      ),
      CalEvent(
        id: '8',
        title: 'NutriApp sprint',
        start: DateTime(base.year, base.month, 14, 14, 0),
        end: DateTime(base.year, base.month, 14, 17, 0),
        category: 'personal',
      ),
      CalEvent(
        id: '9',
        title: 'long run 12k',
        start: DateTime(base.year, base.month, 8, 7, 30),
        end: DateTime(base.year, base.month, 8, 9, 0),
        category: 'ejercicio',
      ),
      CalEvent(
        id: '10',
        title: 'STMS exam',
        start: DateTime(base.year, base.month, 20, 10, 0),
        end: DateTime(base.year, base.month, 20, 12, 0),
        category: 'deadline',
      ),
      CalEvent(
        id: '11',
        title: 'IG carousel',
        start: DateTime(base.year, base.month, 21, 16, 0),
        end: DateTime(base.year, base.month, 21, 18, 0),
        category: 'personal',
      ),
      CalEvent(
        id: '12',
        title: 'gym',
        start: DateTime(base.year, base.month, 18, 13, 0),
        end: DateTime(base.year, base.month, 18, 14, 30),
        category: 'ejercicio',
      ),
    ];
  }
}
