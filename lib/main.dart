import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/theme_provider.dart';
import 'services/calendar_service.dart';
import 'screens/calendar_screen.dart';
import 'screens/sign_in_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CalendarService()),
      ],
      child: const AestheticCalApp(),
    ),
  );
}

class AestheticCalApp extends StatelessWidget {
  const AestheticCalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final calSvc = context.watch<CalendarService>();

    return MaterialApp(
      title: 'Aesthetic Cal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeProvider.currentTheme.primaryColor,
          background: themeProvider.currentTheme.backgroundColor,
        ),
        fontFamily: themeProvider.currentTheme.fontFamily,
        useMaterial3: true,
      ),
      home: calSvc.isSignedIn
          ? const CalendarScreen()
          : const SignInScreen(),
    );
  }
}
