import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/cal_event.dart';
import '../theme/theme_provider.dart';
import '../services/calendar_service.dart';

class EventEditor extends StatefulWidget {
  final CalEvent? existing;
  final DateTime? initialDate;

  const EventEditor({super.key, this.existing, this.initialDate});

  static Future<void> show(BuildContext context,
      {CalEvent? existing, DateTime? initialDate}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EventEditor(existing: existing, initialDate: initialDate),
    );
  }

  @override
  State<EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<EventEditor> {
  late TextEditingController _titleCtrl;
  late TextEditingController _noteCtrl;
  late DateTime _start;
  late DateTime _end;
  late String _category;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final base = widget.initialDate ?? DateTime.now();
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _noteCtrl = TextEditingController(text: e?.note ?? '');
    _start = e?.start ?? DateTime(base.year, base.month, base.day, 9, 0);
    _end = e?.end ?? DateTime(base.year, base.month, base.day, 10, 0);
    _category = e?.category ?? 'personal';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final theme = tp.currentTheme;
    final svc = context.read<CalendarService>();
    final text = GoogleFonts.getFont(theme.fontFamily);

    return Padding(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: theme.backgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Title
            TextField(
              controller: _titleCtrl,
              style: text.copyWith(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: theme.primaryColor),
              decoration: InputDecoration(
                hintText: 'Event title',
                hintStyle: text.copyWith(
                    fontSize: 20, color: theme.primaryColor.withOpacity(0.3),
                    fontStyle: FontStyle.italic),
                border: InputBorder.none,
              ),
              autofocus: widget.existing == null,
            ),
            const SizedBox(height: 4),
            // Category chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: theme.categoryColors.entries.map((entry) {
                  final active = _category == entry.key;
                  return GestureDetector(
                    onTap: () => setState(() => _category = entry.key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? entry.value : entry.value.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(entry.key,
                          style: text.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: active
                                  ? _contrastColor(entry.value)
                                  : theme.primaryColor)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            // Date/time row
            Row(
              children: [
                _TimeButton(
                  label: 'Start',
                  dt: _start,
                  theme: theme,
                  text: text,
                  onPick: (dt) => setState(() {
                    _start = dt;
                    if (_end.isBefore(_start)) {
                      _end = _start.add(const Duration(hours: 1));
                    }
                  }),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('→',
                      style: text.copyWith(color: theme.accentColor)),
                ),
                _TimeButton(
                  label: 'End',
                  dt: _end,
                  theme: theme,
                  text: text,
                  onPick: (dt) => setState(() => _end = dt),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Note
            TextField(
              controller: _noteCtrl,
              style: text.copyWith(fontSize: 14, color: theme.primaryColor),
              decoration: InputDecoration(
                hintText: 'Add a note...',
                hintStyle: text.copyWith(
                    fontSize: 14,
                    color: theme.primaryColor.withOpacity(0.3),
                    fontStyle: FontStyle.italic),
                border: InputBorder.none,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            // Save / delete row
            Row(
              children: [
                if (widget.existing != null)
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded,
                        color: Colors.red[300]),
                    onPressed: () async {
                      await svc.deleteEvent(widget.existing!.id);
                      if (mounted) Navigator.pop(context);
                    },
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel',
                      style: text.copyWith(color: theme.accentColor)),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _saving ? null : () => _save(svc),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _saving
                        ? SizedBox(
                            width: 16, height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.backgroundColor))
                        : Text('Save',
                            style: text.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: theme.backgroundColor)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save(CalendarService svc) async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    final event = CalEvent(
      id: widget.existing?.id ?? '',
      title: _titleCtrl.text.trim(),
      start: _start,
      end: _end,
      category: _category,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );
    if (widget.existing != null) {
      await svc.updateEvent(event);
    } else {
      await svc.createEvent(event);
    }
    if (mounted) Navigator.pop(context);
  }

  Color _contrastColor(Color bg) {
    return bg.computeLuminance() > 0.4
        ? Color.lerp(bg, Colors.black, 0.7)!
        : Color.lerp(bg, Colors.white, 0.9)!;
  }
}

class _TimeButton extends StatelessWidget {
  final String label;
  final DateTime dt;
  final dynamic theme;
  final TextStyle text;
  final Function(DateTime) onPick;

  const _TimeButton({
    required this.label,
    required this.dt,
    required this.theme,
    required this.text,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _pick(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.surfaceColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: theme.primaryColor.withOpacity(0.12), width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: GoogleFonts.getFont(theme.fontFamily,
                    fontSize: 10,
                    color: theme.primaryColor.withOpacity(0.5))),
            Text(
              '${dt.day}/${dt.month}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
              style: GoogleFonts.getFont(theme.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: theme.primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: dt,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(dt),
    );
    if (time == null) return;
    onPick(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }
}
