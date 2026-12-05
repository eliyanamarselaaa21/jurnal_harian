import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/app_router.dart';
import '../core/utils/date_formatter.dart';
import '../providers/auth_provider.dart';
import '../providers/journal_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/journal_card.dart';
import '../widgets/mood_selector.dart';
import '../widgets/weather_card.dart';

/// Halaman Beranda yang menampilkan sapaan personal, kartu cuaca Open-Meteo,
/// ringkasan statistik singkat, 3 entri terbaru, dan tombol cepat tulis jurnal.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authProvider = context.watch<AuthProvider>();
    final journalProvider = context.watch<JournalProvider>();
    final weatherProvider = context.watch<WeatherProvider>();

    final recentEntries = journalProvider.allEntries.take(3).toList();
    final hasEntries = journalProvider.totalEntries > 0;
    final avgMood = journalProvider.averageMood;
    final avgMoodOption =
        hasEntries ? AppMoods.byValue(avgMood.round()) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => context.push(AppRoutes.jurnalBaru),
              icon: const Icon(Icons.edit_note_rounded, size: 20),
              label: const Text('Tulis'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.jurnalBaru),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tulis Jurnal'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait(<Future<void>>[
            journalProvider.refresh(),
            weatherProvider.retry(),
          ]);
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
              children: <Widget>[
                _GreetingBanner(
                  greeting: DateFormatter.greeting(),
                  userName: authProvider.displayName,
                  dateText: DateFormatter.formatFullDate(DateTime.now()),
                  onWriteTap: () => context.push(AppRoutes.jurnalBaru),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 820;
                    final weatherWidget = WeatherCard(
                      weather: weatherProvider.weather,
                      cityName: weatherProvider.cityName,
                      isLoading: weatherProvider.isLoading,
                      errorMessage: weatherProvider.errorMessage,
                      onRetry: weatherProvider.retry,
                      onRefresh: weatherProvider.retry,
                    );

                    final summarySection = _SummaryMetricsRow(
                      totalEntries: journalProvider.totalEntries,
                      averageMoodText:
                          hasEntries ? avgMood.toStringAsFixed(1) : '-',
                      averageMoodLabel:
                          avgMoodOption?.shortLabel ?? 'Belum ada',
                      averageMoodIcon: avgMoodOption?.icon ??
                          Icons.sentiment_satisfied_rounded,
                      averageMoodColor: hasEntries
                          ? moodAccentColor(
                              colorScheme,
                              avgMoodOption!.value,
                            )
                          : colorScheme.primary,
                      streakDays: journalProvider.currentStreakDays,
                    );

                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(flex: 6, child: weatherWidget),
                          const SizedBox(width: 16),
                          Expanded(flex: 5, child: summarySection),
                        ],
                      );
                    }

                    return Column(
                      children: <Widget>[
                        weatherWidget,
                        const SizedBox(height: 16),
                        summarySection,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Catatan Terbaru',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (hasEntries)
                      TextButton.icon(
                        onPressed: () => context.go(AppRoutes.jurnal),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('Lihat semua'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                if (journalProvider.isLoading && recentEntries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (recentEntries.isEmpty)
                  _HomeEmptyJournalCard(
                    onWriteTap: () => context.push(AppRoutes.jurnalBaru),
                  )
                else
                  Column(
                    children: recentEntries.asMap().entries.map((item) {
                      final entry = item.value;
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: item.key == recentEntries.length - 1 ? 0 : 12,
                        ),
                        child: JournalCard(
                          entry: entry,
                          index: item.key,
                          onTap: () =>
                              context.push(AppRoutes.jurnalDetail(entry.id)),
                        ),
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GreetingBanner extends StatelessWidget {
  const _GreetingBanner({
    required this.greeting,
    required this.userName,
    required this.dateText,
    required this.onWriteTap,
  });

  final String greeting;
  final String userName;
  final String dateText;
  final VoidCallback onWriteTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 520;
            final textBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  dateText,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$greeting, $userName',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Bagaimana perjalanan harimu? Luangkan sejenak untuk '
                  'mencatat pikiran dan perasaanmu.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            );

            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  textBlock,
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: onWriteTap,
                    icon: const Icon(Icons.edit_note_rounded),
                    label: const Text('Tulis Catatan Hari Ini'),
                  ),
                ],
              );
            }

            return Row(
              children: <Widget>[
                Expanded(child: textBlock),
                const SizedBox(width: 20),
                FilledButton.icon(
                  onPressed: onWriteTap,
                  icon: const Icon(Icons.edit_note_rounded),
                  label: const Text('Tulis Catatan'),
                ),
              ],
            );
          },
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 360.ms, curve: Curves.easeOut)
        .slideY(begin: 0.05, end: 0, curve: Curves.easeOut);
  }
}

class _SummaryMetricsRow extends StatelessWidget {
  const _SummaryMetricsRow({
    required this.totalEntries,
    required this.averageMoodText,
    required this.averageMoodLabel,
    required this.averageMoodIcon,
    required this.averageMoodColor,
    required this.streakDays,
  });

  final int totalEntries;
  final String averageMoodText;
  final String averageMoodLabel;
  final IconData averageMoodIcon;
  final Color averageMoodColor;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: _MetricTile(
            icon: Icons.menu_book_rounded,
            iconColor: colorScheme.primary,
            value: '$totalEntries',
            label: 'Total Jurnal',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricTile(
            icon: averageMoodIcon,
            iconColor: averageMoodColor,
            value: averageMoodText,
            label: 'Mood ($averageMoodLabel)',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricTile(
            icon: Icons.local_fire_department_rounded,
            iconColor: colorScheme.tertiary,
            value: '$streakDays hr',
            label: 'Konsisten',
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeEmptyJournalCard extends StatelessWidget {
  const _HomeEmptyJournalCard({required this.onWriteTap});

  final VoidCallback onWriteTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.auto_stories_outlined,
                size: 36,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Halaman Pertamamu Menanti',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Belum ada catatan yang tersimpan. Mulai abadikan momen kecil '
              'atau refleksi hari ini.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onWriteTap,
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Tulis Jurnal Pertama'),
            ),
          ],
        ),
      ),
    );
  }
}
