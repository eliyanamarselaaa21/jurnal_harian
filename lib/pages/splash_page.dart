import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';

/// Halaman Splash beranimasi halus dengan nuansa Dusty Rose yang tampil
/// selama proses inisialisasi autentikasi awal berlangsung.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final roseScheme = AppTheme.colorSchemeFor(AppNuansa.rose, brightness);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              roseScheme.surface,
              roseScheme.primaryContainer.withValues(alpha: 0.55),
              roseScheme.secondaryContainer.withValues(alpha: 0.45),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: roseScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: roseScheme.primary.withValues(alpha: 0.22),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.auto_stories_rounded,
                      size: 46,
                      color: roseScheme.onPrimaryContainer,
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 550.ms, curve: Curves.easeOut)
                      .scale(
                        begin: const Offset(0.84, 0.84),
                        end: const Offset(1.0, 1.0),
                        duration: 600.ms,
                        curve: Curves.easeOutBack,
                      ),
                  const SizedBox(height: 24),
                  Text(
                    AppConstants.appName,
                    textAlign: TextAlign.center,
                    style: textTheme.headlineMedium?.copyWith(
                      color: roseScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                      .animate(delay: 150.ms)
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 8),
                  Text(
                    AppConstants.appTagline,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: roseScheme.onSurfaceVariant,
                    ),
                  )
                      .animate(delay: 280.ms)
                      .fadeIn(duration: 500.ms)
                      .slideY(begin: 0.2, end: 0, curve: Curves.easeOut),
                  const SizedBox(height: 36),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.8,
                      color: roseScheme.primary,
                    ),
                  ).animate(delay: 400.ms).fadeIn(duration: 450.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
