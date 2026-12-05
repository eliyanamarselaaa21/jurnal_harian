import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/app_router.dart';
import '../core/utils/date_formatter.dart';
import '../models/journal_entry.dart';
import '../providers/journal_provider.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/mood_selector.dart';

/// Halaman tampilan penuh entri jurnal beserta aksi ubah dan hapus.
class JournalDetailPage extends StatefulWidget {
  const JournalDetailPage({
    super.key,
    required this.entryId,
  });

  final String entryId;

  @override
  State<JournalDetailPage> createState() => _JournalDetailPageState();
}

class _JournalDetailPageState extends State<JournalDetailPage> {
  bool _isDeleting = false;

  Future<void> _handleDelete(JournalEntry entry) async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Hapus Catatan?',
      message:
          'Catatan "${entry.judul}" akan dihapus permanen dan tidak dapat dikembalikan.',
      confirmLabel: 'Hapus',
      cancelLabel: 'Batal',
      isDestructive: true,
      icon: Icons.delete_outline_rounded,
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _isDeleting = true;
    });

    final journalProvider = context.read<JournalProvider>();
    final success = await journalProvider.deleteEntry(entry.id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan jurnal berhasil dihapus.')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.jurnal);
      }
    } else {
      setState(() {
        _isDeleting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            journalProvider.errorMessage ?? 'Gagal menghapus catatan jurnal.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final journalProvider = context.watch<JournalProvider>();
    final entry = journalProvider.findById(widget.entryId);

    if (entry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Jurnal')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.article_outlined,
                  size: 52,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 12),
                Text(
                  journalProvider.isLoading
                      ? 'Memuat catatan...'
                      : 'Catatan tidak ditemukan',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                if (!journalProvider.isLoading)
                  OutlinedButton(
                    onPressed: () => context.go(AppRoutes.jurnal),
                    child: const Text('Kembali ke Daftar Jurnal'),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final mood = AppMoods.byValue(entry.mood);
    final moodBg = moodContainerColor(colorScheme, mood.value);
    final moodFg = moodOnContainerColor(colorScheme, mood.value);
    final wasEdited =
        entry.updatedAt.difference(entry.createdAt).inMinutes >= 1;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Jurnal'),
        actions: <Widget>[
          IconButton(
            onPressed: _isDeleting
                ? null
                : () => context.push(AppRoutes.jurnalEdit(entry.id)),
            tooltip: 'Ubah catatan',
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _isDeleting ? null : () => _handleDelete(entry),
            tooltip: 'Hapus catatan',
            icon: _isDeleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    Icons.delete_outline_rounded,
                    color: colorScheme.error,
                  ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: moodBg,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(mood.icon, size: 17, color: moodFg),
                                const SizedBox(width: 6),
                                Text(
                                  mood.label,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: moodFg,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 15,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${DateFormatter.formatFullDate(entry.tanggal)} • '
                                '${DateFormatter.formatTime(entry.tanggal)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        entry.judul,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                        ),
                      ),
                      if (entry.cuaca != null) ...<Widget>[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.secondaryContainer
                                .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                entry.cuaca!.icon,
                                size: 24,
                                color: colorScheme.onSecondaryContainer,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Cuaca saat menulis di ${entry.cuaca!.kota}',
                                      style:
                                          theme.textTheme.labelMedium?.copyWith(
                                        color: colorScheme.onSecondaryContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${entry.cuaca!.kondisi} • ${entry.cuaca!.suhuFormatted}'
                                      '${entry.cuaca!.kelembapan != null ? ' • Kelembapan ${entry.cuaca!.kelembapan}%' : ''}',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSecondaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 18),
                      SelectableText(
                        entry.isi,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.7,
                        ),
                      ),
                      if (entry.tag.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 24),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: entry.tag
                              .map(
                                (tag) => Chip(
                                  label: Text('#$tag'),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (wasEdited) ...<Widget>[
                        const SizedBox(height: 20),
                        Text(
                          'Terakhir diperbarui ${DateFormatter.formatDateTime(entry.updatedAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: <Widget>[
                          FilledButton.icon(
                            onPressed: _isDeleting
                                ? null
                                : () => context
                                    .push(AppRoutes.jurnalEdit(entry.id)),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('Ubah Catatan'),
                          ),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colorScheme.error,
                              side: BorderSide(color: colorScheme.error),
                            ),
                            onPressed:
                                _isDeleting ? null : () => _handleDelete(entry),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('Hapus'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 340.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.04, end: 0, curve: Curves.easeOut),
            ],
          ),
        ),
      ),
    );
  }
}
