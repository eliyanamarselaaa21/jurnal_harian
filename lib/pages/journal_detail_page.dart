import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/app_router.dart';
import '../core/utils/date_formatter.dart';
import '../providers/journal_provider.dart';

/// Kerangka awal halaman Detail Jurnal. Akan dilengkapi pada tahap berikutnya.
class JournalDetailPage extends StatelessWidget {
  const JournalDetailPage({
    super.key,
    required this.entryId,
  });

  final String entryId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entry = context.watch<JournalProvider>().findById(entryId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Jurnal'),
        actions: <Widget>[
          if (entry != null)
            IconButton(
              onPressed: () => context.push(AppRoutes.jurnalEdit(entry.id)),
              tooltip: 'Ubah Catatan',
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
          child: entry == null
              ? const Center(child: Text('Catatan jurnal tidak ditemukan.'))
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: <Widget>[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              entry.judul,
                              style: theme.textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              DateFormatter.formatFullDate(entry.tanggal),
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              entry.isi,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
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
