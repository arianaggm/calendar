import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../theme/month_theme.dart';

class ThemeEditor extends StatefulWidget {
  const ThemeEditor({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ThemeEditor(),
    );
  }

  @override
  State<ThemeEditor> createState() => _ThemeEditorState();
}

class _ThemeEditorState extends State<ThemeEditor> {
  int _tab = 0; // 0=presets, 1=colors, 2=font

  static const _fonts = [
    'Playfair Display',
    'Cormorant Garamond',
    'Lato',
    'Montserrat',
    'DM Serif Display',
    'Libre Baskerville',
    'Josefin Sans',
    'Raleway',
  ];

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final theme = tp.currentTheme;
    final bg = theme.backgroundColor;
    final primary = theme.primaryColor;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: primary.withOpacity(0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'Theme · ${_monthLabel(tp.focusedMonth)}',
                  style: GoogleFonts.getFont(theme.fontFamily, fontSize: 18,
                      fontWeight: FontWeight.w700, color: primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _tab_('Presets', 0, primary, theme),
                const SizedBox(width: 8),
                _tab_('Colors', 1, primary, theme),
                const SizedBox(width: 8),
                _tab_('Font', 2, primary, theme),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(child: _tabContent(tp, theme)),
        ],
      ),
    );
  }

  Widget _tab_(String label, int idx, Color primary, MonthTheme theme) {
    final active = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? primary : primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: GoogleFonts.getFont(theme.fontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: active ? theme.backgroundColor : primary),
        ),
      ),
    );
  }

  Widget _tabContent(ThemeProvider tp, MonthTheme theme) {
    switch (_tab) {
      case 0:
        return _PresetsTab(tp: tp, theme: theme);
      case 1:
        return _ColorsTab(tp: tp, theme: theme);
      case 2:
        return _FontTab(tp: tp, theme: theme, fonts: _fonts);
      default:
        return const SizedBox();
    }
  }

  String _monthLabel(DateTime d) {
    const names = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${names[d.month]} ${d.year}';
  }
}

class _PresetsTab extends StatelessWidget {
  final ThemeProvider tp;
  final MonthTheme theme;
  const _PresetsTab({required this.tp, required this.theme});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: tp.presets.map((preset) {
        final isActive = preset.name == theme.name;
        return GestureDetector(
          onTap: () { tp.applyPreset(preset); Navigator.pop(context); },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: preset.backgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isActive ? preset.primaryColor : preset.primaryColor.withOpacity(0.15),
                width: isActive ? 2 : 0.5,
              ),
            ),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preset.name,
                      style: GoogleFonts.getFont(
                        preset.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: preset.primaryColor,
                      ),
                    ),
                    Text(
                      preset.fontFamily,
                      style: GoogleFonts.getFont(
                        preset.fontFamily,
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: preset.accentColor,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: preset.categoryColors.values.take(4).map((c) =>
                    Container(
                      width: 16,
                      height: 16,
                      margin: const EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ).toList(),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ColorsTab extends StatelessWidget {
  final ThemeProvider tp;
  final MonthTheme theme;
  const _ColorsTab({required this.tp, required this.theme});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        _ColorRow('Background', theme.backgroundColor,
            (c) => tp.updateColor(background: c), theme),
        _ColorRow('Primary', theme.primaryColor,
            (c) => tp.updateColor(primary: c), theme),
        _ColorRow('Accent', theme.accentColor,
            (c) => tp.updateColor(accent: c), theme),
        const SizedBox(height: 16),
        Text('Categories',
            style: GoogleFonts.getFont(theme.fontFamily,
                fontSize: 13, fontWeight: FontWeight.w600,
                color: theme.primaryColor.withOpacity(0.6))),
        const SizedBox(height: 8),
        ...theme.categoryColors.entries.map((entry) =>
          _ColorRow(entry.key, entry.value,
              (c) => tp.updateCategoryColor(entry.key, c), theme)),
      ],
    );
  }
}

class _ColorRow extends StatelessWidget {
  final String label;
  final Color color;
  final Function(Color) onChanged;
  final MonthTheme theme;

  const _ColorRow(this.label, this.color, this.onChanged, this.theme);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style: GoogleFonts.getFont(theme.fontFamily,
                    fontSize: 14, color: theme.primaryColor)),
          ),
          GestureDetector(
            onTap: () => _pickColor(context),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: theme.primaryColor.withOpacity(0.2), width: 0.5),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '#${color.value.toRadixString(16).substring(2).toUpperCase()}',
            style: GoogleFonts.getFont(theme.fontFamily,
                fontSize: 12,
                color: theme.primaryColor.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  void _pickColor(BuildContext context) {
    // In a real app, use flutter_colorpicker package
    // For week 1 mock, show simple color options
    final options = [
      Colors.pink[200]!, Colors.purple[200]!, Colors.blue[200]!,
      Colors.teal[200]!, Colors.amber[200]!, Colors.red[200]!,
      const Color(0xFFAB92BF), const Color(0xFF655A7C),
      const Color(0xFF9FAA74), const Color(0xFFC66F80),
    ];
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: theme.backgroundColor,
        title: Text('Pick color',
            style: GoogleFonts.getFont(theme.fontFamily,
                color: theme.primaryColor)),
        content: Wrap(
          spacing: 8, runSpacing: 8,
          children: options.map((c) => GestureDetector(
            onTap: () { onChanged(c); Navigator.pop(context); },
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(8),
                border: c == color
                    ? Border.all(color: theme.primaryColor, width: 2)
                    : null,
              ),
            ),
          )).toList(),
        ),
      ),
    );
  }
}

class _FontTab extends StatelessWidget {
  final ThemeProvider tp;
  final MonthTheme theme;
  final List<String> fonts;
  const _FontTab({required this.tp, required this.theme, required this.fonts});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: fonts.map((font) {
        final isActive = font == theme.fontFamily;
        return GestureDetector(
          onTap: () { tp.updateFont(font); Navigator.pop(context); },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isActive
                  ? theme.primaryColor.withOpacity(0.08)
                  : theme.surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive
                    ? theme.primaryColor
                    : theme.primaryColor.withOpacity(0.1),
                width: isActive ? 1.5 : 0.5,
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Aa  $font',
                  style: GoogleFonts.getFont(font,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: theme.primaryColor),
                ),
                const Spacer(),
                if (isActive)
                  Icon(Icons.check_rounded,
                      size: 18, color: theme.primaryColor),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
