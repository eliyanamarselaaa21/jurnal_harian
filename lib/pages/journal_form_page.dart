import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/app_router.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/validators.dart';
import '../models/journal_entry.dart';
import '../models/weather_model.dart';
import '../providers/journal_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/mood_selector.dart';

/// Halaman formulir untuk menulis catatan jurnal baru maupun mengubah catatan
/// yang sudah ada, lengkap dengan pemilih tanggal, mood, tag dinamis, dan
/// opsi melampirkan kondisi cuaca saat ini.
class JournalFormPage extends StatefulWidget {
  const JournalFormPage({
    super.key,
    this.entryId,
  });

  final String? entryId;

  bool get isEditing => entryId != null && entryId!.isNotEmpty;

  @override
  State<JournalFormPage> createState() => _JournalFormPageState();
}

class _JournalFormPageState extends State<JournalFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  int _selectedMood = 4;
  final List<String> _tags = <String>[];

  bool _attachWeather = true;
  WeatherInfo? _attachedWeather;
  JournalEntry? _editingEntry;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final journalProvider = context.read<JournalProvider>();
    final weatherProvider = context.read<WeatherProvider>();

    if (widget.isEditing) {
      final existing = journalProvider.findById(widget.entryId!);
      _editingEntry = existing;
      if (existing != null) {
        _titleController.text = existing.judul;
        _contentController.text = existing.isi;
        _selectedDate = existing.tanggal;
        _selectedMood = existing.mood;
        _tags
          ..clear()
          ..addAll(existing.tag);
        _attachedWeather = existing.cuaca;
        _attachWeather = existing.cuaca != null;
      }
    } else {
      _attachedWeather = weatherProvider.weather;
      _attachWeather = weatherProvider.weather != null;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: 'Pilih Tanggal Catatan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        _selectedDate.hour,
        _selectedDate.minute,
      );
    });
  }

  void _addTag(String raw) {
    final clean = raw.trim().replaceAll('#', '');
    if (clean.isEmpty) return;

    if (_tags.length >= AppConstants.maxTagsPerEntry) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Maksimal ${AppConstants.maxTagsPerEntry} tag per catatan.',
          ),
        ),
      );
      return;
    }

    final exists = _tags.any((t) => t.toLowerCase() == clean.toLowerCase());
    if (!exists) {
      setState(() {
        _tags.add(clean);
      });
    }
    _tagController.clear();
  }

  void _toggleSuggestedTag(String tag) {
    final existingIndex =
        _tags.indexWhere((t) => t.toLowerCase() == tag.toLowerCase());
    if (existingIndex >= 0) {
      setState(() {
        _tags.removeAt(existingIndex);
      });
    } else {
      _addTag(tag);
    }
  }

  Future<void> _toggleWeatherAttachment(bool enabled) async {
    if (!enabled) {
      setState(() {
        _attachWeather = false;
      });
      return;
    }

    final weatherProvider = context.read<WeatherProvider>();
    if (_attachedWeather == null && weatherProvider.weather == null) {
      setState(() {
        _attachWeather = true;
      });
      await weatherProvider.retry();
      if (!mounted) return;
      setState(() {
        _attachedWeather = weatherProvider.weather;
      });
      return;
    }

    setState(() {
      _attachWeather = true;
      _attachedWeather ??= weatherProvider.weather;
    });
  }

  Future<void> _refreshWeatherForEntry() async {
    final weatherProvider = context.read<WeatherProvider>();
    await weatherProvider.retry();
    if (!mounted) return;
    if (weatherProvider.weather != null) {
      setState(() {
        _attachedWeather = weatherProvider.weather;
        _attachWeather = true;
      });
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    if (_tagController.text.trim().isNotEmpty) {
      _addTag(_tagController.text);
    }

    final journalProvider = context.read<JournalProvider>();
    final weatherProvider = context.read<WeatherProvider>();
    final weatherToSave =
        _attachWeather ? (_attachedWeather ?? weatherProvider.weather) : null;

    if (widget.isEditing && _editingEntry != null) {
      final updated = _editingEntry!.copyWith(
        judul: _titleController.text.trim(),
        isi: _contentController.text.trim(),
        mood: _selectedMood,
        tag: List<String>.from(_tags),
        tanggal: _selectedDate,
        cuaca: weatherToSave,
        clearCuaca: !_attachWeather || weatherToSave == null,
      );

      final ok = await journalProvider.updateEntry(updated);
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perubahan catatan berhasil disimpan.')),
        );
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.jurnalDetail(updated.id));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              journalProvider.errorMessage ??
                  'Gagal memperbarui catatan jurnal.',
            ),
          ),
        );
      }
      return;
    }

    final created = await journalProvider.createEntry(
      judul: _titleController.text.trim(),
      isi: _contentController.text.trim(),
      mood: _selectedMood,
      tag: List<String>.from(_tags),
      tanggal: _selectedDate,
      cuaca: weatherToSave,
    );

    if (!mounted) return;
    if (created != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan jurnal berhasil disimpan.')),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.jurnalDetail(created.id));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            journalProvider.errorMessage ?? 'Gagal menyimpan catatan jurnal.',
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
    final weatherProvider = context.watch<WeatherProvider>();

    if (widget.isEditing && _editingEntry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ubah Jurnal')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text('Catatan yang ingin diubah tidak ditemukan.'),
                const SizedBox(height: 16),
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

    final activeWeather = _attachedWeather ?? weatherProvider.weather;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Ubah Jurnal' : 'Tulis Jurnal Baru'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        TextFormField(
                          controller: _titleController,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                          maxLength: AppConstants.maxTitleLength,
                          validator: (value) =>
                              AppValidators.requiredWithMaxLength(
                            value,
                            fieldName: 'Judul catatan',
                            maxLength: AppConstants.maxTitleLength,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Judul Catatan',
                            hintText: 'Beri judul singkat untuk harimu...',
                            prefixIcon: Icon(Icons.title_rounded),
                            counterText: '',
                          ),
                        ),
                        const SizedBox(height: 16),
                        InkWell(
                          onTap: _pickDate,
                          borderRadius: BorderRadius.circular(14),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Tanggal Catatan',
                              prefixIcon: Icon(Icons.calendar_month_rounded),
                              suffixIcon: Icon(Icons.edit_calendar_outlined),
                            ),
                            child: Text(
                              DateFormatter.formatFullDate(_selectedDate),
                              style: theme.textTheme.bodyLarge,
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        MoodSelector(
                          selectedMood: _selectedMood,
                          onChanged: (value) {
                            setState(() {
                              _selectedMood = value;
                            });
                          },
                        ),
                        const SizedBox(height: 22),
                        TextFormField(
                          controller: _contentController,
                          textCapitalization: TextCapitalization.sentences,
                          keyboardType: TextInputType.multiline,
                          minLines: 7,
                          maxLines: 14,
                          validator: (value) =>
                              AppValidators.requiredWithMaxLength(
                            value,
                            fieldName: 'Isi catatan',
                            maxLength: AppConstants.maxContentLength,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Ceritakan Harimu',
                            hintText:
                                'Tuliskan pikiran, rasa syukur, atau refleksimu di sini...',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Tag Catatan (${_tags.length}/${AppConstants.maxTagsPerEntry})',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _tagController,
                                textInputAction: TextInputAction.done,
                                onSubmitted: _addTag,
                                decoration: const InputDecoration(
                                  hintText: 'Tambah tag, mis. Syukur',
                                  prefixIcon: Icon(Icons.tag_rounded),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            FilledButton.tonalIcon(
                              onPressed: () => _addTag(_tagController.text),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Tambah'),
                            ),
                          ],
                        ),
                        if (_tags.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _tags
                                .map(
                                  (tag) => InputChip(
                                    label: Text('#$tag'),
                                    onDeleted: () {
                                      setState(() {
                                        _tags.remove(tag);
                                      });
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Text(
                          'Saran tag cepat',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: AppConstants.suggestedTags.map((tag) {
                            final isSelected = _tags.any(
                              (item) => item.toLowerCase() == tag.toLowerCase(),
                            );
                            return FilterChip(
                              label: Text('#$tag'),
                              selected: isSelected,
                              onSelected: (_) => _toggleSuggestedTag(tag),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                          ),
                          child: Column(
                            children: <Widget>[
                              SwitchListTile(
                                value: _attachWeather,
                                onChanged: _toggleWeatherAttachment,
                                title: const Text(
                                  'Lampirkan kondisi cuaca saat ini',
                                ),
                                subtitle: Text(
                                  activeWeather != null
                                      ? '${activeWeather.kota}: ${activeWeather.kondisi}, ${activeWeather.suhuFormatted}'
                                      : weatherProvider.isLoading
                                          ? 'Sedang memuat data cuaca...'
                                          : 'Data cuaca belum tersedia',
                                ),
                                secondary: Icon(
                                  activeWeather?.icon ??
                                      Icons.wb_cloudy_outlined,
                                  color: colorScheme.primary,
                                ),
                              ),
                              if (_attachWeather &&
                                  (activeWeather == null ||
                                      widget.isEditing)) ...<Widget>[
                                const Divider(height: 1),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          weatherProvider.errorMessage ??
                                              'Perbarui dengan cuaca terbaru di ${weatherProvider.cityName}.',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            color: colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                      TextButton.icon(
                                        onPressed: weatherProvider.isLoading
                                            ? null
                                            : _refreshWeatherForEntry,
                                        icon: const Icon(
                                          Icons.refresh_rounded,
                                          size: 18,
                                        ),
                                        label: const Text('Muat cuaca'),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 26),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: journalProvider.isSaving
                                    ? null
                                    : () => context.pop(),
                                child: const Text('Batal'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: FilledButton.icon(
                                onPressed:
                                    journalProvider.isSaving ? null : _submit,
                                icon: journalProvider.isSaving
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: colorScheme.onPrimary,
                                        ),
                                      )
                                    : const Icon(Icons.check_rounded),
                                label: Text(
                                  widget.isEditing
                                      ? 'Simpan Perubahan'
                                      : 'Simpan Catatan',
                                ),
                              ),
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
      ),
    );
  }
}
