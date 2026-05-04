import 'package:flutter/material.dart';

class MonthTheme {
  final String name;
  final Color backgroundColor;
  final Color primaryColor;
  final Color accentColor;
  final Color surfaceColor;
  final Color textColor;
  final String fontFamily;
  final Map<String, Color> categoryColors;

  const MonthTheme({
    required this.name,
    required this.backgroundColor,
    required this.primaryColor,
    required this.accentColor,
    required this.surfaceColor,
    required this.textColor,
    required this.fontFamily,
    required this.categoryColors,
  });

  MonthTheme copyWith({
    String? name,
    Color? backgroundColor,
    Color? primaryColor,
    Color? accentColor,
    Color? surfaceColor,
    Color? textColor,
    String? fontFamily,
    Map<String, Color>? categoryColors,
  }) {
    return MonthTheme(
      name: name ?? this.name,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      primaryColor: primaryColor ?? this.primaryColor,
      accentColor: accentColor ?? this.accentColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      textColor: textColor ?? this.textColor,
      fontFamily: fontFamily ?? this.fontFamily,
      categoryColors: categoryColors ?? this.categoryColors,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'backgroundColor': backgroundColor.value,
    'primaryColor': primaryColor.value,
    'accentColor': accentColor.value,
    'surfaceColor': surfaceColor.value,
    'textColor': textColor.value,
    'fontFamily': fontFamily,
    'categoryColors': categoryColors.map((k, v) => MapEntry(k, v.value)),
  };

  factory MonthTheme.fromJson(Map<String, dynamic> json) => MonthTheme(
    name: json['name'],
    backgroundColor: Color(json['backgroundColor']),
    primaryColor: Color(json['primaryColor']),
    accentColor: Color(json['accentColor']),
    surfaceColor: Color(json['surfaceColor']),
    textColor: Color(json['textColor']),
    fontFamily: json['fontFamily'],
    categoryColors: (json['categoryColors'] as Map<String, dynamic>)
        .map((k, v) => MapEntry(k, Color(v as int))),
  );
}

// Preset palettes
class MonthThemes {
  static const amethyst = MonthTheme(
    name: 'Amethyst',
    backgroundColor: Color(0xFFFDF1E2), // Linen
    primaryColor: Color(0xFF655A7C),    // Dolphin
    accentColor: Color(0xFFAB92BF),     // Amethyst
    surfaceColor: Color(0xFFF5EEF8),
    textColor: Color(0xFF3D2A55),
    fontFamily: 'Playfair Display',
    categoryColors: {
      'universidad': Color(0xFFAB92BF),
      'trabajo': Color(0xFF655A7C),
      'ejercicio': Color(0xFFD4C8E2),
      'deadline': Color(0xFF4A3A5A),
      'personal': Color(0xFFEDE0F5),
    },
  );

  static const matchaStrawberry = MonthTheme(
    name: 'Matcha Strawberry',
    backgroundColor: Color(0xFFFAF8F5),
    primaryColor: Color(0xFF4A6644),
    accentColor: Color(0xFFC66F80),
    surfaceColor: Color(0xFFF4F1EC),
    textColor: Color(0xFF2A2420),
    fontFamily: 'Lato',
    categoryColors: {
      'universidad': Color(0xFFF4C7D0),
      'trabajo': Color(0xFF9FAA74),
      'ejercicio': Color(0xFFD7DAB3),
      'deadline': Color(0xFFC66F80),
      'personal': Color(0xFFFCEBF1),
    },
  );

  static const vanilla = MonthTheme(
    name: 'Vanilla',
    backgroundColor: Color(0xFFFFFBF0),
    primaryColor: Color(0xFF8B7355),
    accentColor: Color(0xFFD4A96A),
    surfaceColor: Color(0xFFFFF8E7),
    textColor: Color(0xFF3D2B1F),
    fontFamily: 'Cormorant Garamond',
    categoryColors: {
      'universidad': Color(0xFFD4A96A),
      'trabajo': Color(0xFF8B7355),
      'ejercicio': Color(0xFFE8D5B7),
      'deadline': Color(0xFF5C3D2E),
      'personal': Color(0xFFFFF0D4),
    },
  );

  static List<MonthTheme> get presets => [amethyst, matchaStrawberry, vanilla];
}
