import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/constants/app_constants.dart';

/// Mengembalikan warna aksen lembut dari [ColorScheme] sesuai nilai mood (1–5).
Color moodAccentColor(ColorScheme colorScheme, int mood) {
  switch (mood.clamp(1, 5)) {
    case 1:
      return colorScheme.error;
    case 2:
      return colorScheme.secondary;
    case 3:
      return colorScheme.onSurfaceVariant;
    case 4:
      return colorScheme.tertiary;
    case 5:
    default:
      return colorScheme.primary;
  }
}

/// Mengembalikan warna latar lembut dari [ColorScheme] sesuai nilai mood (1–5).
Color moodContainerColor(ColorScheme colorScheme, int mood) {
  switch (mood.clamp(1, 5)) {
    case 1:
      return colorScheme.errorContainer;
    case 2:
      return colorScheme.secondaryContainer;
    case 3:
      return colorScheme.surfaceContainerHighest;
    case 4:
      return colorScheme.tertiaryContainer;
    case 5:
    default:
      return colorScheme.primaryContainer;
  }
}

/// Mengembalikan warna teks/ikon di atas [moodContainerColor].
Color moodOnContainerColor(ColorScheme colorScheme, int mood) {
  switch (mood.clamp(1, 5)) {
    case 1:
      return colorScheme.onErrorContainer;
    case 2:
      return colorScheme.onSecondaryContainer;
    case 3:
      return colorScheme.onSurfaceVariant;
    case 4:
      return colorScheme.onTertiaryContainer;
    case 5:
    default:
      return colorScheme.onPrimaryContainer;
  }
}

/// Pemilih mood 1–5 interaktif beranimasi menggunakan ikon Material dan
/// warna lembut dari [ColorScheme].
class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.selectedMood,
    required this.onChanged,
    this.title = 'Bagaimana suasana hatimu?',
  });

  final int selectedMood;
  final ValueChanged<int> onChanged;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeOption = AppMoods.byValue(selectedMood);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: moodContainerColor(colorScheme, activeOption.value),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                activeOption.label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: moodOnContainerColor(colorScheme, activeOption.value),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 420;
            return Row(
              children: AppMoods.values.asMap().entries.map((entry) {
                final index = entry.key;
                final option = entry.value;
                final isSelected = option.value == selectedMood;
                final containerColor =
                    moodContainerColor(colorScheme, option.value);
                final onContainer =
                    moodOnContainerColor(colorScheme, option.value);
                final accent = moodAccentColor(colorScheme, option.value);

                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: index == AppMoods.values.length - 1 ? 0 : 8,
                    ),
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      label: 'Mood ${option.label}',
                      child: InkWell(
                        onTap: () => onChanged(option.value),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: EdgeInsets.symmetric(
                            vertical: isCompact ? 10 : 12,
                            horizontal: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? containerColor
                                : colorScheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? accent
                                  : colorScheme.outlineVariant,
                              width: isSelected ? 1.8 : 1,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                option.icon,
                                size: isCompact ? 24 : 28,
                                color: isSelected
                                    ? onContainer
                                    : colorScheme.onSurfaceVariant,
                              )
                                  .animate(target: isSelected ? 1 : 0)
                                  .scale(
                                    begin: const Offset(1.0, 1.0),
                                    end: const Offset(1.16, 1.16),
                                    duration: 220.ms,
                                    curve: Curves.easeOutBack,
                                  ),
                              const SizedBox(height: 6),
                              Text(
                                option.shortLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: isSelected
                                      ? onContainer
                                      : colorScheme.onSurfaceVariant,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                      .animate(delay: Duration(milliseconds: 45 * index))
                      .fadeIn(duration: 260.ms)
                      .slideY(begin: 0.1, end: 0, curve: Curves.easeOut),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
