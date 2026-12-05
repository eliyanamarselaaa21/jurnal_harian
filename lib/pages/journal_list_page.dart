import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/app_router.dart';
import '../models/journal_entry.dart';
import '../providers/journal_provider.dart';
import '../widgets/journal_card.dart';

/// Halaman Daftar Jurnal lengkap dengan pencarian kata kunci (judul/isi),
/// filter mood 1–5, filter tag, serta tampilan kosong yang hangat.
class JournalListPage extends StatefulWidget {
  const JournalListPage({super.key});

  @override
  State<JournalListPage> createState() => _JournalListPageState();
}

class _JournalListPageState extends State<JournalListPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<JournalProvider>().searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetAllFilters(JournalProvider provider) {
    _searchController.clear();
    provider.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final journalProvider = context.watch<JournalProvider>();
    final entries = journalProvider.filteredEntries;
    final availableTags = journalProvider.availableTags;

    if (_searchController.text != journalProvider.searchQuery &&
        journalProvider.searchQuery.isEmpty) {
      _searchController.clear();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Jurnal'),
        actions: <Widget>[
          if (journalProvider.hasActiveFilters)
            TextButton.icon(
              onPressed: () => _resetAllFilters(journalProvider),
              icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
              label: const Text('Reset'),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.jurnalBaru),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tulis'),
      ),
      body: RefreshIndicator(
        onRefresh: journalProvider.refresh,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppConstants.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              children: <Widget>[
                TextField(
                  controller: _searchController,
                  onChanged: journalProvider.setSearchQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari judul atau isi catatan...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              journalProvider.setSearchQuery('');
                            },
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      FilterChip(
                        label: const Text('Semua Mood'),
                        selected: journalProvider.selectedMood == null,
                        onSelected: (_) =>
                            journalProvider.setSelectedMood(null),
                      ),
                      const SizedBox(width: 8),
                      ...AppMoods.values.map((mood) {
                        final isSelected =
                            journalProvider.selectedMood == mood.value;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: Icon(mood.icon, size: 17),
                            label: Text(mood.shortLabel),
                            selected: isSelected,
                            onSelected: (selected) {
                              journalProvider.setSelectedMood(
                                selected ? mood.value : null,
                              );
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                if (availableTags.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: <Widget>[
                        ChoiceChip(
                          label: const Text('Semua Tag'),
                          selected: journalProvider.selectedTag == null,
                          onSelected: (_) =>
                              journalProvider.setSelectedTag(null),
                        ),
                        const SizedBox(width: 8),
                        ...availableTags.map((tag) {
                          final isSelected = journalProvider.selectedTag == tag;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text('#$tag'),
                              selected: isSelected,
                              onSelected: (selected) {
                                journalProvider.setSelectedTag(
                                  selected ? tag : null,
                                );
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (journalProvider.isLoading && entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (entries.isEmpty)
                  _EmptyJournalState(
                    hasAnyEntries: journalProvider.allEntries.isNotEmpty,
                    hasActiveFilters: journalProvider.hasActiveFilters,
                    onResetFilters: () => _resetAllFilters(journalProvider),
                    onCreateTap: () => context.push(AppRoutes.jurnalBaru),
                  )
                else ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Menampilkan ${entries.length} dari ${journalProvider.totalEntries} catatan',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  _ResponsiveJournalCollection(entries: entries),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResponsiveJournalCollection extends StatelessWidget {
  const _ResponsiveJournalCollection({required this.entries});

  final List<JournalEntry> entries;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 760;

        if (!useTwoColumns) {
          return Column(
            children: entries.asMap().entries.map((item) {
              final entry = item.value;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: item.key == entries.length - 1 ? 0 : 12,
                ),
                child: JournalCard(
                  entry: entry,
                  index: item.key,
                  onTap: () => context.push(AppRoutes.jurnalDetail(entry.id)),
                ),
              );
            }).toList(),
          );
        }

        final rows = <Widget>[];
        for (var i = 0; i < entries.length; i += 2) {
          final first = entries[i];
          final second = (i + 1 < entries.length) ? entries[i + 1] : null;
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: i + 2 >= entries.length ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: JournalCard(
                      entry: first,
                      index: i,
                      onTap: () =>
                          context.push(AppRoutes.jurnalDetail(first.id)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: second == null
                        ? const SizedBox.shrink()
                        : JournalCard(
                            entry: second,
                            index: i + 1,
                            onTap: () => context.push(
                              AppRoutes.jurnalDetail(second.id),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

class _EmptyJournalState extends StatelessWidget {
  const _EmptyJournalState({
    required this.hasAnyEntries,
    required this.hasActiveFilters,
    required this.onResetFilters,
    required this.onCreateTap,
  });

  final bool hasAnyEntries;
  final bool hasActiveFilters;
  final VoidCallback onResetFilters;
  final VoidCallback onCreateTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final isFilteredEmpty = hasAnyEntries && hasActiveFilters;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                isFilteredEmpty
                    ? Icons.search_off_rounded
                    : Icons.menu_book_outlined,
                size: 42,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isFilteredEmpty
                  ? 'Catatan Tidak Ditemukan'
                  : 'Belum Ada Catatan Jurnal',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              isFilteredEmpty
                  ? 'Tidak ada entri yang cocok dengan kata kunci atau filter saat ini.'
                  : 'Setiap cerita berharga. Mulai tulis catatan pertamamu hari ini.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            if (isFilteredEmpty)
              OutlinedButton.icon(
                onPressed: onResetFilters,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reset Pencarian & Filter'),
              )
            else
              FilledButton.icon(
                onPressed: onCreateTap,
                icon: const Icon(Icons.edit_note_rounded),
                label: const Text('Tulis Jurnal Pertama'),
              ),
          ],
        ),
      ),
    );
  }
}
