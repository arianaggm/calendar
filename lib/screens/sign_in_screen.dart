import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../services/calendar_service.dart';
import '../theme/month_theme.dart';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<CalendarService>();
    final theme = MonthThemes.amethyst;
    final text = GoogleFonts.getFont(theme.fontFamily);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'aesthetic\ncal',
                style: text.copyWith(
                  fontSize: 52,
                  fontWeight: FontWeight.w700,
                  color: theme.primaryColor,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'your calendar, your palette.',
                style: text.copyWith(
                  fontSize: 16,
                  fontStyle: FontStyle.italic,
                  color: theme.accentColor,
                ),
              ),
              const SizedBox(height: 48),
              // Color swatches decorative
              Row(
                children: [
                  theme.backgroundColor,
                  theme.accentColor,
                  theme.primaryColor,
                  const Color(0xFF4A3A5A),
                  const Color(0xFFD4C8E2),
                ].map((c) => Container(
                  width: 32, height: 32,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: c,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.primaryColor.withOpacity(0.15),
                      width: 0.5,
                    ),
                  ),
                )).toList(),
              ),
              const SizedBox(height: 48),
              if (svc.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    svc.error!,
                    style: text.copyWith(fontSize: 12, color: Colors.red[300]),
                  ),
                ),
              // Sign in button
              SizedBox(
                width: double.infinity,
                child: GestureDetector(
                  onTap: svc.loading ? null : svc.signIn,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: svc.loading
                          ? SizedBox(
                              width: 20, height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.backgroundColor,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.network(
                                  'https://www.gstatic.com/firebasejs/ui/2.0.0/images/auth/google.svg',
                                  width: 18, height: 18,
                                  errorBuilder: (_, __, ___) => const SizedBox(width: 18),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Continue with Google',
                                  style: text.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: theme.backgroundColor,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'syncs with your existing Google Calendar',
                  style: text.copyWith(
                    fontSize: 12,
                    color: theme.primaryColor.withOpacity(0.4),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
