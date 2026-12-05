import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/validators.dart';
import '../models/weather_model.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/confirm_dialog.dart';

/// Halaman Profil Pembuat Aplikasi serta Pengaturan Akun & Tampilan.
class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final GlobalKey<FormState> _profileFormKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  String? _lastSyncedKey;
  CityLocation? _selectedCity;
  bool _isSavingProfile = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = context.read<AuthProvider>();
    final syncKey =
        '${authProvider.uid}|${authProvider.displayName}|${authProvider.selectedCity}';
    if (_lastSyncedKey != syncKey) {
      final isFirstSync = _lastSyncedKey == null;
      final previousParts = _lastSyncedKey?.split('|');
      final prevName =
          previousParts != null && previousParts.length > 1 ? previousParts[1] : '';
      final prevCity =
          previousParts != null && previousParts.length > 2 ? previousParts[2] : '';

      if (isFirstSync || _nameController.text.trim() == prevName) {
        _nameController.text = authProvider.displayName;
      }
      if (isFirstSync || _cityController.text.trim() == prevCity) {
        _cityController.text = authProvider.selectedCity;
      }
      _lastSyncedKey = syncKey;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _searchCities() async {
    FocusScope.of(context).unfocus();
    final query = _cityController.text.trim();
    if (query.isEmpty) {
      _showSnackBar('Masukkan nama kota terlebih dahulu untuk dicari.');
      return;
    }
    await context.read<WeatherProvider>().searchCities(query);
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();
    final form = _profileFormKey.currentState;
    if (form == null || !form.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final weatherProvider = context.read<WeatherProvider>();

    setState(() {
      _isSavingProfile = true;
    });

    try {
      final typedName = _nameController.text.trim();
      final typedCity = _cityController.text.trim();

      var targetCity = authProvider.selectedCity;
      double? targetLat = authProvider.profile?.lat ?? AppConstants.defaultLat;
      double? targetLon = authProvider.profile?.lon ?? AppConstants.defaultLon;

      if (_selectedCity != null && _selectedCity!.nama == typedCity) {
        targetCity = _selectedCity!.nama;
        targetLat = _selectedCity!.lat;
        targetLon = _selectedCity!.lon;
      } else if (typedCity.isNotEmpty &&
          typedCity.toLowerCase() != authProvider.selectedCity.toLowerCase()) {
        await weatherProvider.searchCities(typedCity);
        if (!mounted) return;
        final matches = weatherProvider.searchResults;
        if (matches.isEmpty) {
          _showSnackBar(
            'Kota "$typedCity" tidak ditemukan di Open-Meteo. '
            'Silakan pilih dari hasil pencarian kota.',
          );
          return;
        }
        final firstMatch = matches.first;
        targetCity = firstMatch.nama;
        targetLat = firstMatch.lat;
        targetLon = firstMatch.lon;
        _selectedCity = firstMatch;
        _cityController.text = firstMatch.nama;
        weatherProvider.clearSearch();
      } else if (typedCity.isEmpty) {
        targetCity = AppConstants.defaultCity;
        targetLat = AppConstants.defaultLat;
        targetLon = AppConstants.defaultLon;
        _cityController.text = targetCity;
      }

      final success = await authProvider.updateProfile(
        nama: typedName,
        kota: targetCity,
        lat: targetLat,
        lon: targetLon,
      );

      if (!mounted) return;

      if (success) {
        weatherProvider.clearSearch();
        await weatherProvider.fetchWeather(
          cityName: targetCity,
          lat: targetLat,
          lon: targetLon,
          forceRefresh: true,
        );
        if (!mounted) return;
        _showSnackBar('Profil dan lokasi cuaca berhasil diperbarui.');
      } else {
        _showSnackBar(
          authProvider.errorMessage ?? 'Gagal menyimpan perubahan profil.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSavingProfile = false;
        });
      }
    }
  }

  Future<void> _openChangePasswordDialog() async {
    final changed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _ChangePasswordDialog(),
    );

    if (changed == true && mounted) {
      _showSnackBar('Kata sandi berhasil diperbarui.');
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Keluar dari Akun?',
      message:
          'Anda perlu masuk kembali untuk mengakses catatan jurnal pribadi Anda.',
      confirmLabel: 'Keluar',
      cancelLabel: 'Batal',
      icon: Icons.logout_rounded,
    );

    if (!confirmed || !mounted) return;

    final authProvider = context.read<AuthProvider>();
    await authProvider.logout();

    if (mounted && authProvider.errorMessage != null) {
      _showSnackBar(authProvider.errorMessage!);
    }
  }

  Future<void> _handleDeleteAccount() async {
    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Hapus Akun Permanen?',
      message:
          'Seluruh catatan jurnal, data profil, dan akun Anda akan dihapus '
          'secara permanen dan tidak dapat dipulihkan.',
      confirmLabel: 'Lanjutkan',
      cancelLabel: 'Batal',
      isDestructive: true,
      icon: Icons.delete_forever_rounded,
    );

    if (!confirmed || !mounted) return;

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountVerificationDialog(),
    );

    if (deleted == true && mounted) {
      _showSnackBar('Akun dan seluruh data Anda berhasil dihapus.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final weatherProvider = context.watch<WeatherProvider>();

    final accountCard = _AccountProfileCard(
      formKey: _profileFormKey,
      nameController: _nameController,
      cityController: _cityController,
      email: authProvider.email,
      displayName: authProvider.displayName,
      currentCity: authProvider.selectedCity,
      selectedCity: _selectedCity,
      isSaving: _isSavingProfile || authProvider.isLoading,
      isSearchingCities: weatherProvider.isSearchingCities,
      searchResults: weatherProvider.searchResults,
      searchError: weatherProvider.searchError,
      onCityChanged: (value) {
        if (_selectedCity != null && _selectedCity!.nama != value.trim()) {
          setState(() {
            _selectedCity = null;
          });
        }
        if (value.trim().isEmpty) {
          weatherProvider.clearSearch();
        }
      },
      onSearchCities: _searchCities,
      onSelectCity: (city) {
        setState(() {
          _selectedCity = city;
          _cityController.text = city.nama;
        });
        weatherProvider.clearSearch();
      },
      onSave: _saveProfile,
    );

    final appearanceCard = _AppearanceSettingsCard(
      currentNuansa: themeProvider.nuansa,
      isDarkMode: themeProvider.isDarkMode,
      onSelectNuansa: themeProvider.setNuansa,
      onToggleDarkMode: themeProvider.setDarkMode,
    );

    final securityCard = _SecurityActionsCard(
      isBusy: authProvider.isLoading,
      onChangePassword: _openChangePasswordDialog,
      onLogout: _handleLogout,
      onDeleteAccount: _handleDeleteAccount,
    );

    const creatorCard = _CreatorProfileCard();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil & Pengaturan'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 860;

              if (isWide) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          flex: 6,
                          child: Column(
                            children: <Widget>[
                              accountCard,
                              const SizedBox(height: 16),
                              appearanceCard,
                              const SizedBox(height: 16),
                              securityCard,
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          flex: 5,
                          child: creatorCard,
                        ),
                      ],
                    ),
                  ],
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                children: <Widget>[
                  accountCard,
                  const SizedBox(height: 16),
                  appearanceCard,
                  const SizedBox(height: 16),
                  securityCard,
                  const SizedBox(height: 16),
                  creatorCard,
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CreatorProfileCard extends StatelessWidget {
  const _CreatorProfileCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        colorScheme.primary,
                        colorScheme.tertiary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(
                    Icons.school_rounded,
                    size: 28,
                    color: colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Profil Pembuat Aplikasi',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${AppConstants.appName} v${AppConstants.appVersion}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: const Column(
                children: <Widget>[
                  _CreatorInfoRow(
                    icon: Icons.person_outline_rounded,
                    label: 'Nama',
                    value: CreatorProfileDefaults.nama,
                  ),
                  Divider(height: 20),
                  _CreatorInfoRow(
                    icon: Icons.badge_outlined,
                    label: 'NIM',
                    value: CreatorProfileDefaults.nim,
                  ),
                  Divider(height: 20),
                  _CreatorInfoRow(
                    icon: Icons.class_outlined,
                    label: 'Kelas / Prodi',
                    value: CreatorProfileDefaults.kelasProdi,
                  ),
                  Divider(height: 20),
                  _CreatorInfoRow(
                    icon: Icons.account_balance_outlined,
                    label: 'Universitas',
                    value: CreatorProfileDefaults.universitas,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.auto_stories_rounded,
                        size: 18,
                        color: colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Tujuan Aplikasi ${AppConstants.appName}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CreatorProfileDefaults.tujuanAplikasi,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: 60.ms)
        .fadeIn(duration: 360.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, curve: Curves.easeOut);
  }
}

class _CreatorInfoRow extends StatelessWidget {
  const _CreatorInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 19, color: colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AccountProfileCard extends StatelessWidget {
  const _AccountProfileCard({
    required this.formKey,
    required this.nameController,
    required this.cityController,
    required this.email,
    required this.displayName,
    required this.currentCity,
    required this.selectedCity,
    required this.isSaving,
    required this.isSearchingCities,
    required this.searchResults,
    required this.searchError,
    required this.onCityChanged,
    required this.onSearchCities,
    required this.onSelectCity,
    required this.onSave,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController cityController;
  final String email;
  final String displayName;
  final String currentCity;
  final CityLocation? selectedCity;
  final bool isSaving;
  final bool isSearchingCities;
  final List<CityLocation> searchResults;
  final String? searchError;
  final ValueChanged<String> onCityChanged;
  final VoidCallback onSearchCities;
  final ValueChanged<CityLocation> onSelectCity;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final initial =
        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'J';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: colorScheme.primaryContainer,
                    foregroundColor: colorScheme.onPrimaryContainer,
                    child: Text(
                      initial,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email.isNotEmpty ? email : '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Pengaturan Profil & Domisili',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: nameController,
                enabled: !isSaving,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) => AppValidators.requiredWithMaxLength(
                  value,
                  fieldName: 'Nama tampilan',
                  maxLength: AppConstants.maxNameLength,
                ),
                decoration: const InputDecoration(
                  labelText: 'Nama Tampilan',
                  hintText: 'Masukkan nama panggilan Anda',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: cityController,
                enabled: !isSaving,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.search,
                maxLength: AppConstants.maxNameLength,
                onChanged: onCityChanged,
                onFieldSubmitted: (_) => onSearchCities(),
                decoration: InputDecoration(
                  labelText: 'Kota Domisili (Cuaca Open-Meteo)',
                  hintText: 'Contoh: Kuningan, Bandung, Jakarta',
                  helperText: selectedCity != null
                      ? 'Dipilih: ${selectedCity!.displayName}'
                      : 'Kota aktif saat ini: $currentCity. Ketik lalu tekan cari.',
                  counterText: '',
                  prefixIcon: const Icon(Icons.location_city_rounded),
                  suffixIcon: isSearchingCities
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : IconButton(
                          onPressed: isSaving ? null : onSearchCities,
                          tooltip: 'Cari kota via Open-Meteo',
                          icon: const Icon(Icons.search_rounded),
                        ),
                ),
              ),
              if (searchError != null) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  searchError!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
              if (searchResults.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                Container(
                  constraints: const BoxConstraints(maxHeight: 190),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: searchResults.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final city = searchResults[index];
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.place_outlined,
                          size: 20,
                          color: colorScheme.primary,
                        ),
                        title: Text(city.displayName),
                        subtitle: Text(
                          'Lat ${city.lat.toStringAsFixed(2)}, '
                          'Lon ${city.lon.toStringAsFixed(2)}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        onTap: () => onSelectCity(city),
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: isSaving ? null : onSave,
                icon: isSaving
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: colorScheme.onPrimary,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  isSaving ? 'Menyimpan...' : 'Simpan Profil & Lokasi Cuaca',
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 340.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, curve: Curves.easeOut);
  }
}

class _AppearanceSettingsCard extends StatelessWidget {
  const _AppearanceSettingsCard({
    required this.currentNuansa,
    required this.isDarkMode,
    required this.onSelectNuansa,
    required this.onToggleDarkMode,
  });

  final AppNuansa currentNuansa;
  final bool isDarkMode;
  final ValueChanged<AppNuansa> onSelectNuansa;
  final ValueChanged<bool> onToggleDarkMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Tampilan & Nuansa Warna',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Pilih 4 tema nuansa lembut dan atur mode terang atau gelap.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < 460;
                final itemWidth = isCompact
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 12) / 2;

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: AppNuansa.values.map((nuansa) {
                    final isSelected = nuansa == currentNuansa;
                    final primaryPreview = AppTheme.previewPrimaryColor(nuansa);
                    final cardPreview = AppTheme.previewCardColor(nuansa);

                    return SizedBox(
                      width: itemWidth,
                      child: InkWell(
                        onTap: () => onSelectNuansa(nuansa),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colorScheme.primaryContainer
                                    .withValues(alpha: 0.45)
                                : colorScheme.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? colorScheme.primary
                                  : colorScheme.outlineVariant,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              Container(
                                width: 38,
                                height: 38,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: cardPreview,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: primaryPreview.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: primaryPreview,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      nuansa.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      nuansa.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected) ...<Widget>[
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: colorScheme.primary,
                                  size: 22,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 16),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_outlined,
                color: colorScheme.primary,
              ),
              title: const Text('Mode Gelap'),
              subtitle: const Text('Tampilan nyaman saat menulis di malam hari'),
              value: isDarkMode,
              onChanged: onToggleDarkMode,
            ),
          ],
        ),
      ),
    )
        .animate(delay: 40.ms)
        .fadeIn(duration: 340.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, curve: Curves.easeOut);
  }
}

class _SecurityActionsCard extends StatelessWidget {
  const _SecurityActionsCard({
    required this.isBusy,
    required this.onChangePassword,
    required this.onLogout,
    required this.onDeleteAccount,
  });

  final bool isBusy;
  final VoidCallback onChangePassword;
  final VoidCallback onLogout;
  final VoidCallback onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Keamanan & Akun',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Kelola kata sandi, sesi masuk, atau penghapusan akun.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              leading: Icon(
                Icons.lock_reset_rounded,
                color: colorScheme.primary,
              ),
              title: const Text('Ganti Kata Sandi'),
              subtitle: const Text('Minimal 8 karakter dan mengandung angka'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: isBusy ? null : onChangePassword,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: isBusy ? null : onLogout,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Keluar'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    side: BorderSide(color: colorScheme.error),
                  ),
                  onPressed: isBusy ? null : onDeleteAccount,
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('Hapus Akun'),
                ),
              ],
            ),
          ],
        ),
      ),
    )
        .animate(delay: 80.ms)
        .fadeIn(duration: 340.ms, curve: Curves.easeOut)
        .slideY(begin: 0.04, end: 0, curve: Curves.easeOut);
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.changePassword(
      currentPassword: _currentController.text,
      newPassword: _newController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSubmitting = false;
        _errorText = authProvider.errorMessage ?? 'Gagal mengganti kata sandi.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      icon: Icon(Icons.lock_reset_rounded, color: colorScheme.primary),
      title: const Text('Ganti Kata Sandi'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (_errorText != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _errorText!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                          ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _currentController,
                  enabled: !_isSubmitting,
                  obscureText: _obscureCurrent,
                  textInputAction: TextInputAction.next,
                  validator: (value) => AppValidators.requiredField(
                    value,
                    fieldName: 'Kata sandi lama',
                  ),
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi Lama',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureCurrent = !_obscureCurrent;
                        });
                      },
                      icon: Icon(
                        _obscureCurrent
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _newController,
                  enabled: !_isSubmitting,
                  obscureText: _obscureNew,
                  textInputAction: TextInputAction.next,
                  validator: AppValidators.password,
                  decoration: InputDecoration(
                    labelText: 'Kata Sandi Baru',
                    hintText: 'Min. 8 karakter + angka',
                    prefixIcon: const Icon(Icons.vpn_key_outlined),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureNew = !_obscureNew;
                        });
                      },
                      icon: Icon(
                        _obscureNew
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirmController,
                  enabled: !_isSubmitting,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  validator: (value) => AppValidators.confirmPassword(
                    value,
                    _newController.text,
                  ),
                  onFieldSubmitted: (_) => _isSubmitting ? null : _submit(),
                  decoration: InputDecoration(
                    labelText: 'Konfirmasi Kata Sandi Baru',
                    prefixIcon: const Icon(Icons.check_circle_outline_rounded),
                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          _obscureConfirm = !_obscureConfirm;
                        });
                      },
                      icon: Icon(
                        _obscureConfirm
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed:
              _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.onPrimary,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}

class _DeleteAccountVerificationDialog extends StatefulWidget {
  const _DeleteAccountVerificationDialog();

  @override
  State<_DeleteAccountVerificationDialog> createState() =>
      _DeleteAccountVerificationDialogState();
}

class _DeleteAccountVerificationDialogState
    extends State<_DeleteAccountVerificationDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitDelete() async {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.deleteAccount(
      currentPassword: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _isSubmitting = false;
        _errorText = authProvider.errorMessage ?? 'Gagal menghapus akun.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: colorScheme.error),
      title: const Text('Verifikasi Kata Sandi'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Masukkan kata sandi Anda saat ini untuk mengonfirmasi '
                'penghapusan seluruh catatan jurnal dan akun.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 14),
              if (_errorText != null) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _errorText!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _passwordController,
                enabled: !_isSubmitting,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                validator: (value) => AppValidators.requiredField(
                  value,
                  fieldName: 'Kata sandi',
                ),
                onFieldSubmitted: (_) => _isSubmitting ? null : _submitDelete(),
                decoration: InputDecoration(
                  labelText: 'Kata Sandi Saat Ini',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed:
              _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: _isSubmitting ? null : _submitDelete,
          child: _isSubmitting
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.onError,
                  ),
                )
              : const Text('Hapus Permanen'),
        ),
      ],
    );
  }
}
