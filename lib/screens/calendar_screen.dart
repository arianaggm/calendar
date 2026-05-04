import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../models/cal_event.dart';
import '../services/calendar_service.dart';
import '../widgets/month_view.dart';
import '../widgets/week_view.dart';
import '../widgets/theme_editor.dart';
import '../widgets/event_editor.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  bool _isMonthView = true;
  late DateTime _weekStart;
  List<CalEvent> _events = [];
  bool _loadingEvents = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _weekStart = now.subtract(Duration(days: now.weekday - 1));
  }

  Future<void> _fetchEvents() async {
    final svc = context.read<CalendarService>();
    print('_fetchEvents called, apiReady: ${svc.apiReady}');
    if (!mounted) return;
    setState(() => _loadingEvents = true);
    final tp = context.read<ThemeProvider>();
    final events = await svc.fetchEventsForMonth(
        tp.focusedMonth.year, tp.focusedMonth.month);
    print('got ${events.length} events, mounted: $mounted');
    if (!mounted) return;
    print('setState called');
    setState(() {
      _events = List.from(events);
      _loadingEvents = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final svc = context.watch<CalendarService>();
    final theme = tp.currentTheme;
    final textStyle = GoogleFonts.getFont(theme.fontFamily);
    final events = _events;

    // Trigger fetch when API becomes ready
    if (svc.apiReady && _events.isEmpty && !_loadingEvents) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _fetchEvents());
    }

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            _TopBar(
              theme: theme,
              textStyle: textStyle,
              isMonthView: _isMonthView,
              onToggleView: () => setState(() => _isMonthView = !_isMonthView),
              onThemePressed: () => ThemeEditor.show(context),
              onPrevMonth: () {
                final m = tp.focusedMonth;
                tp.setMonth(DateTime(m.year, m.month - 1));
                _fetchEvents();
                if (!_isMonthView) setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7)));
              },
              onNextMonth: () {
                final m = tp.focusedMonth;
                tp.setMonth(DateTime(m.year, m.month + 1));
                _fetchEvents();
                if (!_isMonthView) setState(() => _weekStart = _weekStart.add(const Duration(days: 7)));
              },
            ),
            // Calendar
            Expanded(
              child: Stack(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _isMonthView
                        ? MonthView(key: ValueKey('month-${tp.focusedMonth}'), events: events)
                        : WeekView(key: ValueKey('week-$_weekStart'), events: events, weekStart: _weekStart),
                  ),
                  if (_loadingEvents)
                    Center(
                      child: CircularProgressIndicator(color: theme.accentColor),
                    ),
                ],
              ),
            ),
            // Category legend
            _Legend(theme: theme, textStyle: textStyle),
          ],
        ),
      ),
      // FAB to add event
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await EventEditor.show(context);
          _fetchEvents();
        },
        backgroundColor: theme.primaryColor,
        child: Icon(Icons.add, color: theme.backgroundColor),
      ),
    );
  }

  void _showAddEvent(BuildContext context, dynamic theme, TextStyle textStyle) {
    // Week 2: will connect to Google Calendar
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add event',
                style: GoogleFonts.getFont(theme.fontFamily,
                    fontSize: 18, fontWeight: FontWeight.w700,
                    color: theme.primaryColor)),
            const SizedBox(height: 16),
            Text('Google Calendar sync coming in week 2 🗓️',
                style: GoogleFonts.getFont(theme.fontFamily,
                    fontSize: 14, color: theme.accentColor,
                    fontStyle: FontStyle.italic)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final dynamic theme;
  final TextStyle textStyle;
  final bool isMonthView;
  final VoidCallback onToggleView;
  final VoidCallback onThemePressed;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  const _TopBar({
    required this.theme,
    required this.textStyle,
    required this.isMonthView,
    required this.onToggleView,
    required this.onThemePressed,
    required this.onPrevMonth,
    required this.onNextMonth,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.chevron_left_rounded,
                color: theme.primaryColor),
            onPressed: onPrevMonth,
          ),
          IconButton(
            icon: Icon(Icons.chevron_right_rounded,
                color: theme.primaryColor),
            onPressed: onNextMonth,
          ),
          const Spacer(),
          // View toggle
          GestureDetector(
            onTap: onToggleView,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(isMonthView
                      ? Icons.calendar_view_month_rounded
                      : Icons.calendar_view_week_rounded,
                      size: 16, color: theme.primaryColor),
                  const SizedBox(width: 4),
                  Text(isMonthView ? 'Month' : 'Week',
                      style: GoogleFonts.getFont(theme.fontFamily,
                          fontSize: 13, color: theme.primaryColor,
                          fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Theme button
          GestureDetector(
            onTap: onThemePressed,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.palette_outlined,
                  size: 18, color: theme.primaryColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final dynamic theme;
  final TextStyle textStyle;
  const _Legend({required this.theme, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: theme.categoryColors.entries.map<Widget>((entry) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: entry.value,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 4),
              Text(entry.key,
                  style: GoogleFonts.getFont(theme.fontFamily,
                      fontSize: 11,
                      color: theme.primaryColor.withOpacity(0.7),
                      fontStyle: FontStyle.italic)),
            ],
          );
        }).toList(),
      ),
    );
  }
}
