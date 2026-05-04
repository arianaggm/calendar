import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'month_theme.dart';

class ThemeProvider extends ChangeNotifier {
  // month key: "2025-06" → MonthTheme
  final Map<String, MonthTheme> _monthThemes = {};
  DateTime _focusedMonth = DateTime.now();

  ThemeProvider() {
    _load();
  }

  DateTime get focusedMonth => _focusedMonth;

  String get _monthKey =>
      '${_focusedMonth.year}-${_focusedMonth.month.toString().padLeft(2, '0')}';

  MonthTheme get currentTheme =>
      _monthThemes[_monthKey] ?? MonthThemes.amethyst;

  List<MonthTheme> get presets => MonthThemes.presets;

  void setMonth(DateTime month) {
    _focusedMonth = DateTime(month.year, month.month);
    notifyListeners();
  }

  void applyTheme(MonthTheme theme) {
    _monthThemes[_monthKey] = theme;
    _save();
    notifyListeners();
  }

  void applyPreset(MonthTheme preset) => applyTheme(preset);

  void updateColor({
    Color? background,
    Color? primary,
    Color? accent,
  }) {
    final current = currentTheme;
    applyTheme(current.copyWith(
      backgroundColor: background,
      primaryColor: primary,
      accentColor: accent,
    ));
  }

  void updateFont(String fontFamily) {
    applyTheme(currentTheme.copyWith(fontFamily: fontFamily));
  }

  void updateCategoryColor(String category, Color color) {
    final updated = Map<String, Color>.from(currentTheme.categoryColors);
    updated[category] = color;
    applyTheme(currentTheme.copyWith(categoryColors: updated));
  }

  void addCategory(String name, Color color) {
    updateCategoryColor(name, color);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = _monthThemes.map(
      (k, v) => MapEntry(k, jsonEncode(v.toJson())),
    );
    await prefs.setString('month_themes', jsonEncode(encoded));
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('month_themes');
    if (raw != null) {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _monthThemes.addAll(
        decoded.map((k, v) => MapEntry(k, MonthTheme.fromJson(jsonDecode(v)))),
      );
      notifyListeners();
    }
  }
}
