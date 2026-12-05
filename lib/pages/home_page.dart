import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/app_router.dart';
import '../core/utils/date_formatter.dart';
import '../providers/auth_provider.dart';
import '../providers/journal_provider.dart';

/// Kerangka awal halaman Beranda. Akan dilengkapi pada tahap berikutnya.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authProvider = context.watch<AuthProvider>();
    final journalProvider = context.watch<JournalProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.jurnalBaru),
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('Tulis Jurnal'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${DateFormatter.greeting()}, ${authProvider.displayName}',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        DateFormatter.formatFullDate(DateTime.now()),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Total catatan Anda saat ini: ${journalProvider.totalEntries} entri.',
                        style: theme.textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: <Widget>[
                          FilledButton.icon(
                            onPressed: () => context.push(AppRoutes.jurnalBaru),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Buat Catatan Baru'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.go(AppRoutes.jurnal),
                            icon: const Icon(Icons.menu_book_rounded),
                            label: const Text('Lihat Daftar Jurnal'),
                          ),
                        ],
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
