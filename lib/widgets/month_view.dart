import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../models/cal_event.dart';

class MonthView extends StatelessWidget {
  final List<CalEvent> events;
  const MonthView({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final theme = tp.currentTheme;
    final month = tp.focusedMonth;

    final textStyle = GoogleFonts.getFont(theme.fontFamily);

    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // Start on Monday (1) instead of Sunday
    int startOffset = firstDay.weekday - 1; // 0 = Monday

    final monthName = _monthName(month.month);
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      color: theme.backgroundColor,
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 4),
            child: Row(
              children: [
                Text(
                  monthName,
                  style: textStyle.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: theme.primaryColor,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${month.year}',
                  style: textStyle.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w300,
                    color: theme.accentColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          // Weekday headers
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: weekdays.map((d) => Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: textStyle.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: theme.primaryColor.withOpacity(0.5),
                      letterSpacing: 0.1,
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // Grid
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  childAspectRatio: 0.85,
                ),
                itemCount: startOffset + daysInMonth,
                itemBuilder: (context, index) {
                  if (index < startOffset) return const SizedBox();
                  final day = index - startOffset + 1;
                  final date = DateTime(month.year, month.month, day);
                  final dayEvents = events
                      .where((e) =>
                          e.start.year == date.year &&
                          e.start.month == date.month &&
                          e.start.day == date.day)
                      .toList();
                  final isToday = _isToday(date);
                  final isWeekend = date.weekday >= 6;

                  return _DayCell(
                    day: day,
                    events: dayEvents,
                    isToday: isToday,
                    isWeekend: isWeekend,
                    theme: theme,
                    textStyle: textStyle,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime d) {
    final now = DateTime.now();
    return d.year == now.year && d.month == now.month && d.day == now.day;
  }

  String _monthName(int month) {
    const names = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return names[month];
  }
}

class _DayCell extends StatelessWidget {
  final int day;
  final List<CalEvent> events;
  final bool isToday;
  final bool isWeekend;
  final dynamic theme;
  final TextStyle textStyle;

  const _DayCell({
    required this.day,
    required this.events,
    required this.isToday,
    required this.isWeekend,
    required this.theme,
    required this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isToday
        ? theme.primaryColor
        : theme.surfaceColor.withOpacity(isWeekend ? 0.5 : 1.0);
    final numColor = isToday
        ? theme.backgroundColor
        : isWeekend
            ? theme.accentColor
            : theme.primaryColor;

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: theme.primaryColor.withOpacity(0.08),
          width: 0.5,
        ),
      ),
      padding: const EdgeInsets.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$day',
            style: textStyle.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: numColor,
            ),
          ),
          const SizedBox(height: 2),
          ...events.take(2).map((e) => _EventChip(event: e, theme: theme, textStyle: textStyle)),
          if (events.length > 2)
            Text(
              '+${events.length - 2}',
              style: textStyle.copyWith(
                fontSize: 9,
                color: theme.accentColor,
              ),
            ),
        ],
      ),
    );
  }
}

class _EventChip extends StatelessWidget {
  final CalEvent event;
  final dynamic theme;
  final TextStyle textStyle;

  const _EventChip({required this.event, required this.theme, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    final color = theme.categoryColors[event.category] ?? theme.accentColor;
    // Determine readable text color
    final luminance = color.computeLuminance();
    final textColor = luminance > 0.4
        ? Color.lerp(color, Colors.black, 0.6)!
        : Color.lerp(color, Colors.white, 0.9)!;

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        event.title,
        style: textStyle.copyWith(
          fontSize: 9,
          color: textColor,
          fontStyle: FontStyle.italic,
        ),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }
}
