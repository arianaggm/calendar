import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../models/cal_event.dart';

class WeekView extends StatelessWidget {
  final List<CalEvent> events;
  final DateTime weekStart;

  const WeekView({super.key, required this.events, required this.weekStart});

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final theme = tp.currentTheme;
    final textStyle = GoogleFonts.getFont(theme.fontFamily);

    final days = List.generate(7, (i) => weekStart.add(Duration(days: i)));
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    final startHour = 8;
    final endHour = 22;
    final totalHours = endHour - startHour;
    final hourHeight = 60.0;

    return Container(
      color: theme.backgroundColor,
      child: Column(
        children: [
          // Day headers row
          Container(
            decoration: BoxDecoration(
              color: theme.backgroundColor,
              border: Border(
                bottom: BorderSide(
                  color: theme.primaryColor.withOpacity(0.1),
                  width: 0.5,
                ),
              ),
            ),
            padding: const EdgeInsets.only(left: 44, top: 12, bottom: 8),
            child: Row(
              children: List.generate(7, (i) {
                final d = days[i];
                final isToday = _isToday(d);
                return Expanded(
                  child: Column(
                    children: [
                      Text(
                        dayNames[i],
                        style: textStyle.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: theme.primaryColor.withOpacity(0.5),
                          letterSpacing: 0.08,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: isToday
                            ? BoxDecoration(
                                color: theme.primaryColor,
                                shape: BoxShape.circle,
                              )
                            : null,
                        child: Center(
                          child: Text(
                            '${d.day}',
                            style: textStyle.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isToday
                                  ? theme.backgroundColor
                                  : theme.primaryColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          // Scrollable grid
          Expanded(
            child: SingleChildScrollView(
              child: SizedBox(
                height: totalHours * hourHeight,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time labels
                    SizedBox(
                      width: 44,
                      child: Stack(
                        children: List.generate(totalHours, (i) {
                          final hour = startHour + i;
                          return Positioned(
                            top: i * hourHeight - 7,
                            left: 0,
                            right: 4,
                            child: Text(
                              '$hour:00',
                              textAlign: TextAlign.right,
                              style: textStyle.copyWith(
                                fontSize: 10,
                                color: theme.primaryColor.withOpacity(0.35),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    // Day columns
                    Expanded(
                      child: Stack(
                        children: [
                          // Hour grid lines
                          ...List.generate(totalHours, (i) => Positioned(
                            top: i * hourHeight,
                            left: 0,
                            right: 0,
                            child: Divider(
                              height: 0,
                              color: theme.primaryColor.withOpacity(0.07),
                              thickness: 0.5,
                            ),
                          )),
                          // Day columns
                          Row(
                            children: List.generate(7, (dayIdx) {
                              final day = days[dayIdx];
                              final dayEvents = events.where((e) =>
                                e.start.year == day.year &&
                                e.start.month == day.month &&
                                e.start.day == day.day &&
                                !e.isAllDay,
                              ).toList();

                              return Expanded(
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border(
                                          left: BorderSide(
                                            color: theme.primaryColor.withOpacity(0.07),
                                            width: 0.5,
                                          ),
                                        ),
                                      ),
                                    ),
                                    ...dayEvents.map((e) {
                                      final topOffset = ((e.start.hour - startHour) +
                                          e.start.minute / 60.0) * hourHeight;
                                      final height = (e.duration.inMinutes / 60.0) * hourHeight;
                                      final color = theme.categoryColors[e.category] ?? theme.accentColor;
                                      final luminance = color.computeLuminance();
                                      final textColor = luminance > 0.4
                                          ? Color.lerp(color, Colors.black, 0.65)!
                                          : Color.lerp(color, Colors.white, 0.9)!;

                                      return Positioned(
                                        top: topOffset,
                                        left: 1,
                                        right: 1,
                                        height: height.clamp(20.0, double.infinity),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: color,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 5, vertical: 3),
                                          child: Text(
                                            e.title,
                                            style: GoogleFonts.getFont(
                                              theme.fontFamily,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                              fontStyle: FontStyle.italic,
                                              color: textColor,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 2,
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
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
}
