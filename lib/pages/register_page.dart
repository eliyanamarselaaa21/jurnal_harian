import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/router/app_router.dart';
import '../core/utils/validators.dart';
import '../models/weather_model.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/weather_provider.dart';

/// Halaman pendaftaran akun baru responsif yang juga membuat dokumen profil
/// awal pada Firestore `users/{uid}`.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  CityLocation? _selectedCity;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _searchCity() async {
    FocusScope.of(context).unfocus();
    final query = _cityController.text.trim();
    if (query.isEmpty) return;
    await context.read<WeatherProvider>().searchCities(query);
  }

  Future<void> _submitRegister() async {
    FocusScope.of(context).unfocus();
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final themeProvider = context.read<ThemeProvider>();

    final typedCity = _cityController.text.trim();
    final String cityName;
    final double? lat;
    final double? lon;

    if (_selectedCity != null && _selectedCity!.nama == typedCity) {
      cityName = _selectedCity!.nama;
      lat = _selectedCity!.lat;
      lon = _selectedCity!.lon;
    } else if (typedCity.isNotEmpty) {
      cityName = typedCity;
      lat = null;
      lon = null;
    } else {
      cityName = AppConstants.defaultCity;
      lat = AppConstants.defaultLat;
      lon = AppConstants.defaultLon;
    }

    await authProvider.register(
      nama: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      kota: cityName,
      lat: lat,
      lon: lon,
      nuansa: themeProvider.nuansa,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final authProvider = context.watch<AuthProvider>();
    final weatherProvider = context.watch<WeatherProvider>();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Align(
                          alignment: Alignment.center,
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              Icons.person_add_alt_1_rounded,
                              size: 30,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Buat Akun Baru',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Mulai ruang menulis pribadi Anda di ${AppConstants.appName}.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (authProvider.errorMessage != null) ...<Widget>[
                          _RegisterErrorBanner(
                            message: authProvider.errorMessage!,
                          ),
                          const SizedBox(height: 16),
                        ],
                        TextFormField(
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[AutofillHints.name],
                          validator: (value) =>
                              AppValidators.requiredWithMaxLength(
                            value,
                            fieldName: 'Nama lengkap',
                            maxLength: AppConstants.maxNameLength,
                          ),
                          onChanged: (_) => authProvider.clearError(),
                          decoration: const InputDecoration(
                            labelText: 'Nama Lengkap',
                            hintText: 'Masukkan nama Anda',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[AutofillHints.email],
                          validator: AppValidators.email,
                          onChanged: (_) => authProvider.clearError(),
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            hintText: 'nama@email.com',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.next,
                          autofillHints: const <String>[
                            AutofillHints.newPassword,
                          ],
                          validator: AppValidators.password,
                          onChanged: (_) => authProvider.clearError(),
                          decoration: InputDecoration(
                            labelText: 'Kata Sandi',
                            hintText: 'Minimal 8 karakter dan mengandung angka',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              tooltip: _obscurePassword
                                  ? 'Lihat kata sandi'
                                  : 'Sembunyikan kata sandi',
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          textInputAction: TextInputAction.next,
                          validator: (value) => AppValidators.confirmPassword(
                            value,
                            _passwordController.text,
                          ),
                          onChanged: (_) => authProvider.clearError(),
                          decoration: InputDecoration(
                            labelText: 'Konfirmasi Kata Sandi',
                            hintText: 'Ulangi kata sandi Anda',
                            prefixIcon: const Icon(Icons.lock_reset_rounded),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                              tooltip: _obscureConfirmPassword
                                  ? 'Lihat konfirmasi sandi'
                                  : 'Sembunyikan konfirmasi sandi',
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _cityController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          maxLength: AppConstants.maxNameLength,
                          onChanged: (value) {
                            if (_selectedCity != null &&
                                _selectedCity!.nama != value.trim()) {
                              setState(() {
                                _selectedCity = null;
                              });
                            }
                            if (value.trim().isEmpty) {
                              weatherProvider.clearSearch();
                            }
                          },
                          onFieldSubmitted: (_) => _submitRegister(),
                          decoration: InputDecoration(
                            labelText: 'Kota Awal untuk Cuaca (Opsional)',
                            hintText: 'Contoh: Jakarta, Bandung, Yogyakarta',
                            helperText:
                                'Kosongkan untuk memakai kota bawaan (${AppConstants.defaultCity}).',
                            counterText: '',
                            prefixIcon: const Icon(Icons.location_city_rounded),
                            suffixIcon: weatherProvider.isSearchingCities
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : IconButton(
                                    onPressed: _searchCity,
                                    tooltip: 'Cari koordinat kota',
                                    icon: const Icon(Icons.search_rounded),
                                  ),
                          ),
                        ),
                        if (weatherProvider.searchError != null) ...<Widget>[
                          const SizedBox(height: 6),
                          Text(
                            weatherProvider.searchError!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.error,
                            ),
                          ),
                        ],
                        if (weatherProvider.searchResults.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Container(
                            constraints: const BoxConstraints(maxHeight: 160),
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: colorScheme.outlineVariant,
                              ),
                            ),
                            child: ListView.separated(
                              shrinkWrap: true,
                              itemCount: weatherProvider.searchResults.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final city =
                                    weatherProvider.searchResults[index];
                                return ListTile(
                                  dense: true,
                                  leading: Icon(
                                    Icons.place_outlined,
                                    size: 18,
                                    color: colorScheme.primary,
                                  ),
                                  title: Text(city.displayName),
                                  onTap: () {
                                    setState(() {
                                      _selectedCity = city;
                                      _cityController.text = city.nama;
                                    });
                                    weatherProvider.clearSearch();
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 22),
                        FilledButton(
                          onPressed:
                              authProvider.isLoading ? null : _submitRegister,
                          child: authProvider.isLoading
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: colorScheme.onPrimary,
                                  ),
                                )
                              : const Text('Daftar'),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              'Sudah punya akun?',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            TextButton(
                              onPressed: authProvider.isLoading
                                  ? null
                                  : () {
                                      authProvider.clearError();
                                      weatherProvider.clearSearch();
                                      context.go(AppRoutes.login);
                                    },
                              child: const Text('Masuk di sini'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 420.ms, curve: Curves.easeOut)
                  .slideY(begin: 0.06, end: 0, curve: Curves.easeOut),
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterErrorBanner extends StatelessWidget {
  const _RegisterErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onErrorContainer,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
