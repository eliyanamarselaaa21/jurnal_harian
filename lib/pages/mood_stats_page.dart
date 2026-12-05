import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/app_router.dart';
import '../core/utils/date_formatter.dart';
import '../providers/journal_provider.dart';
import '../widgets/mood_selector.dart';

/// Halaman Statistik Mood yang menampilkan kartu ringkasan, grafik garis
/// tren mood 7–14 hari terakhir, serta grafik distribusi frekuensi mood 1–5.
class MoodStatsPage extends StatefulWidget {
  const MoodStatsPage({super.key});

  @override
  State<MoodStatsPage> createState() => _MoodStatsPageState();
}

class _MoodStatsPageState extends State<MoodStatsPage> {
  int _trendDays = 7;
  int? _touchedPieIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final journalProvider = context.watch<JournalProvider>();

    final totalEntries = journalProvider.totalEntries;
    final avgMood = journalProvider.averageMood;
    final dominantMoodValue = journalProvider.dominantMood;
    final streakDays = journalProvider.currentStreakDays;
    final distribution = journalProvider.moodDistribution;
    final trendPoints = journalProvider.getRecentMoodTrend(days: _trendDays);
    final topTags = journalProvider.topTags.take(6).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Mood'),
      ),
      body: RefreshIndicator(
        onRefresh: journalProvider.refresh,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: _buildBody(
              context: context,
              theme: theme,
              colorScheme: colorScheme,
              journalProvider: journalProvider,
              totalEntries: totalEntries,
              avgMood: avgMood,
              dominantMoodValue: dominantMoodValue,
              streakDays: streakDays,
              distribution: distribution,
              trendPoints: trendPoints,
              topTags: topTags,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required ThemeData theme,
    required ColorScheme colorScheme,
    required JournalProvider journalProvider,
    required int totalEntries,
    required double avgMood,
    required int? dominantMoodValue,
    required int streakDays,
    required Map<int, int> distribution,
    required List<MoodTrendPoint> trendPoints,
    required List<MapEntry<String, int>> topTags,
  }) {
    if (journalProvider.isLoading && totalEntries == 0) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const <Widget>[
          SizedBox(height: 120),
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    if (totalEntries == 0) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
        children: <Widget>[
          _EmptyStatsCard(
            onWriteTap: () => context.push(AppRoutes.jurnalBaru),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      children: <Widget>[
        _SummaryCardsGrid(
          totalEntries: totalEntries,
          averageMood: avgMood,
          dominantMoodValue: dominantMoodValue,
          streakDays: streakDays,
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 860;
            final trendCard = _MoodTrendChartCard(
              trendDays: _trendDays,
              points: trendPoints,
              onDaysChanged: (days) {
                setState(() {
                  _trendDays = days;
                });
              },
            );

            final distributionCard = _MoodDistributionCard(
              totalEntries: totalEntries,
              distribution: distribution,
              touchedIndex: _touchedPieIndex,
              onTouchIndexChanged: (index) {
                if (_touchedPieIndex != index) {
                  setState(() {
                    _touchedPieIndex = index;
                  });
                }
              },
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(flex: 7, child: trendCard),
                  const SizedBox(width: 16),
                  Expanded(flex: 5, child: distributionCard),
                ],
              );
            }

            return Column(
              children: <Widget>[
                trendCard,
                const SizedBox(height: 16),
                distributionCard,
              ],
            );
          },
        ),
        if (topTags.isNotEmpty) ...<Widget>[
          const SizedBox(height: 16),
          _TopTagsCard(topTags: topTags),
        ],
      ],
    );
  }
}

class _SummaryCardsGrid extends StatelessWidget {
  const _SummaryCardsGrid({
    required this.totalEntries,
    required this.averageMood,
    required this.dominantMoodValue,
    required this.streakDays,
  });

  final int totalEntries;
  final double averageMood;
  final int? dominantMoodValue;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final avgOption = AppMoods.byValue(averageMood.round());
    final dominantMood = dominantMoodValue;
    final dominantOption =
        dominantMood != null ? AppMoods.byValue(dominantMood) : null;

    final cards = <Widget>[
      _StatSummaryCard(
        icon: Icons.menu_book_rounded,
        iconBg: colorScheme.primaryContainer,
        iconColor: colorScheme.onPrimaryContainer,
        label: 'Total Jurnal',
        value: '$totalEntries',
        subtitle: totalEntries == 1 ? '1 catatan tersimpan' : 'Catatan tersimpan',
        index: 0,
      ),
      _StatSummaryCard(
        icon: avgOption.icon,
        iconBg: moodContainerColor(colorScheme, avgOption.value),
        iconColor: moodOnContainerColor(colorScheme, avgOption.value),
        label: 'Mood Rata-rata',
        value: '${averageMood.toStringAsFixed(1)} / 5',
        subtitle: avgOption.label,
        index: 1,
      ),
      _StatSummaryCard(
        icon: dominantOption?.icon ?? Icons.sentiment_neutral_rounded,
        iconBg: dominantOption != null
            ? moodContainerColor(colorScheme, dominantOption.value)
            : colorScheme.surfaceContainerHighest,
        iconColor: dominantOption != null
            ? moodOnContainerColor(colorScheme, dominantOption.value)
            : colorScheme.onSurfaceVariant,
        label: 'Mood Dominan',
        value: dominantOption?.shortLabel ?? '-',
        subtitle: dominantOption?.label ?? 'Belum tersedia',
        index: 2,
      ),
      _StatSummaryCard(
        icon: Icons.local_fire_department_rounded,
        iconBg: colorScheme.tertiaryContainer,
        iconColor: colorScheme.onTertiaryContainer,
        label: 'Streak Menulis',
        value: '$streakDays hari',
        subtitle: streakDays > 0 ? 'Terus jaga ritmemu' : 'Mulai streak hari ini',
        index: 3,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width >= 760) {
          return Row(
            children: cards
                .asMap()
                .entries
                .map(
                  (entry) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: entry.key == cards.length - 1 ? 0 : 12,
                      ),
                      child: entry.value,
                    ),
                  ),
                )
                .toList(),
          );
        }

        return Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: cards[0]),
                const SizedBox(width: 12),
                Expanded(child: cards[1]),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(child: cards[2]),
                const SizedBox(width: 12),
                Expanded(child: cards[3]),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _StatSummaryCard extends StatelessWidget {
  const _StatSummaryCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.index,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final String subtitle;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 22, color: iconColor),
            ),
            const SizedBox(height: 14),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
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
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: 50 * index))
        .fadeIn(duration: 320.ms, curve: Curves.easeOut)
        .slideY(begin: 0.06, end: 0, curve: Curves.easeOut);
  }
}

class _MoodTrendChartCard extends StatelessWidget {
  const _MoodTrendChartCard({
    required this.trendDays,
    required this.points,
    required this.onDaysChanged,
  });

  final int trendDays;
  final List<MoodTrendPoint> points;
  final ValueChanged<int> onDaysChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final spots = <FlSpot>[];
    for (var i = 0; i < points.length; i++) {
      final avg = points[i].averageMood;
      if (avg != null) {
        spots.add(FlSpot(i.toDouble(), avg));
      }
    }

    final hasDataInRange = spots.isNotEmpty;
    final labelStep = trendDays <= 7 ? 1 : 2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 430;
                final headerText = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Tren Suasana Hati',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Rata-rata skor mood $trendDays hari terakhir',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                );

                final selector = SegmentedButton<int>(
                  segments: const <ButtonSegment<int>>[
                    ButtonSegment<int>(value: 7, label: Text('7 Hari')),
                    ButtonSegment<int>(value: 14, label: Text('14 Hari')),
                  ],
                  selected: <int>{trendDays},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      onDaysChanged(selection.first);
                    }
                  },
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                );

                if (isCompact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      headerText,
                      const SizedBox(height: 12),
                      selector,
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(child: headerText),
                    const SizedBox(width: 12),
                    selector,
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            if (!hasDataInRange)
              Container(
                height: 220,
                alignment: Alignment.center,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.show_chart_rounded,
                      size: 36,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Belum ada catatan dalam $trendDays hari terakhir.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tulis catatan hari ini untuk mulai melihat garis tren moodmu.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              SizedBox(
                height: 240,
                child: LineChart(
                  LineChartData(
                    minX: 0,
                    maxX: (points.length - 1).toDouble(),
                    minY: 0.8,
                    maxY: 5.2,
                    clipData: const FlClipData.all(),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: 1,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.45,
                          ),
                          strokeWidth: 1,
                          dashArray: const <int>[4, 4],
                        );
                      },
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border(
                        left: BorderSide(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                        bottom: BorderSide(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            if (value < 1 || value > 5 || value % 1 != 0) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              space: 8,
                              child: Text(
                                value.toInt().toString(),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 32,
                          interval: 1,
                          getTitlesWidget: (value, meta) {
                            final idx = value.round();
                            if (idx < 0 ||
                                idx >= points.length ||
                                (value - idx).abs() > 0.01) {
                              return const SizedBox.shrink();
                            }
                            final isLast = idx == points.length - 1;
                            if (idx % labelStep != 0 && !isLast) {
                              return const SizedBox.shrink();
                            }
                            return SideTitleWidget(
                              meta: meta,
                              space: 8,
                              fitInside: SideTitleFitInsideData.fromTitleMeta(
                                meta,
                                distanceFromEdge: 2,
                              ),
                              child: Text(
                                DateFormatter.formatDayMonth(points[idx].date),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  fontSize: 10.5,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    lineTouchData: LineTouchData(
                      handleBuiltInTouches: true,
                      touchTooltipData: LineTouchTooltipData(
                        getTooltipColor: (_) => colorScheme.inverseSurface,
                        tooltipBorderRadius: BorderRadius.circular(12),
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            final idx = spot.x.round().clamp(
                                  0,
                                  points.length - 1,
                                );
                            final point = points[idx];
                            final moodOption = AppMoods.byValue(
                              spot.y.round(),
                            );
                            return LineTooltipItem(
                              '${DateFormatter.formatDayMonth(point.date)}\n'
                              '${spot.y.toStringAsFixed(1)} • ${moodOption.shortLabel}\n'
                              '${point.entryCount} catatan',
                              TextStyle(
                                color: colorScheme.onInverseSurface,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    lineBarsData: <LineChartBarData>[
                      LineChartBarData(
                        spots: spots,
                        isCurved: spots.length > 2,
                        curveSmoothness: 0.28,
                        preventCurveOverShooting: true,
                        color: colorScheme.primary,
                        barWidth: 3.2,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            final dotColor = moodAccentColor(
                              colorScheme,
                              spot.y.round(),
                            );
                            return FlDotCirclePainter(
                              radius: 4.5,
                              color: dotColor,
                              strokeWidth: 2.2,
                              strokeColor: colorScheme.surfaceContainerLowest,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              colorScheme.primary.withValues(alpha: 0.24),
                              colorScheme.primary.withValues(alpha: 0.02),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                ),
              ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Skala mood: 1 (Sangat Berat) hingga 5 (Sangat Bahagia). '
                    'Sentuh titik grafik untuk detail.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 380.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, curve: Curves.easeOut);
  }
}

class _MoodDistributionCard extends StatelessWidget {
  const _MoodDistributionCard({
    required this.totalEntries,
    required this.distribution,
    required this.touchedIndex,
    required this.onTouchIndexChanged,
  });

  final int totalEntries;
  final Map<int, int> distribution;
  final int? touchedIndex;
  final ValueChanged<int?> onTouchIndexChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final activeMoods = AppMoods.values
        .where((option) => (distribution[option.value] ?? 0) > 0)
        .toList();

    final sections = activeMoods.asMap().entries.map((item) {
      final index = item.key;
      final option = item.value;
      final count = distribution[option.value] ?? 0;
      final isTouched = index == touchedIndex;
      final percent = totalEntries > 0 ? (count / totalEntries * 100) : 0.0;
      final sliceColor = moodAccentColor(colorScheme, option.value);

      return PieChartSectionData(
        value: count.toDouble(),
        color: sliceColor,
        radius: isTouched ? 54 : 46,
        title: percent >= 10 ? '${percent.round()}%' : '',
        titleStyle: theme.textTheme.labelSmall?.copyWith(
          color: colorScheme.surfaceContainerLowest,
          fontWeight: FontWeight.w700,
        ),
        borderSide: BorderSide(
          color: colorScheme.surfaceContainerLow,
          width: 2,
        ),
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Distribusi Mood 1–5',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 2),
            Text(
              'Proporsi suasana hati dari seluruh catatan',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 196,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 42,
                      sectionsSpace: 2,
                      startDegreeOffset: -90,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {
                          if (!event.isInterestedForInteractions ||
                              response == null ||
                              response.touchedSection == null) {
                            onTouchIndexChanged(null);
                            return;
                          }
                          final idx =
                              response.touchedSection!.touchedSectionIndex;
                          onTouchIndexChanged(idx >= 0 ? idx : null);
                        },
                      ),
                    ),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        '$totalEntries',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Catatan',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Column(
              children: AppMoods.values.reversed.map((option) {
                final count = distribution[option.value] ?? 0;
                final ratio = totalEntries > 0 ? count / totalEntries : 0.0;
                final percent = (ratio * 100).round();
                final accent = moodAccentColor(colorScheme, option.value);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: accent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(option.icon, size: 17, color: accent),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${option.value}. ${option.label}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '$count ($percent%)',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 6,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    )
        .animate(delay: 80.ms)
        .fadeIn(duration: 380.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, curve: Curves.easeOut);
  }
}

class _TopTagsCard extends StatelessWidget {
  const _TopTagsCard({required this.topTags});

  final List<MapEntry<String, int>> topTags;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.sell_outlined,
                  size: 20,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Topik yang Sering Ditulis',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: topTags
                  .map(
                    (item) => Chip(
                      label: Text('#${item.key} • ${item.value}x'),
                      visualDensity: VisualDensity.compact,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStatsCard extends StatelessWidget {
  const _EmptyStatsCard({required this.onWriteTap});

  final VoidCallback onWriteTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.insights_rounded,
                size: 40,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum Ada Statistik Mood',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(
                'Mulai tulis catatan jurnal pertamamu dan pilih suasana hati '
                'hari ini. Grafik tren serta distribusi mood akan tampil '
                'otomatis di sini.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onWriteTap,
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Tulis Jurnal Pertama'),
            ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 360.ms, curve: Curves.easeOut)
        .slideY(begin: 0.05, end: 0, curve: Curves.easeOut);
  }
}
