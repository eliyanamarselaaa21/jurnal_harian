import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../pages/home_page.dart';
import '../../pages/journal_detail_page.dart';
import '../../pages/journal_form_page.dart';
import '../../pages/journal_list_page.dart';
import '../../pages/login_page.dart';
import '../../pages/mood_stats_page.dart';
import '../../pages/profile_settings_page.dart';
import '../../pages/register_page.dart';
import '../../pages/splash_page.dart';
import '../../providers/auth_provider.dart';
import '../../providers/journal_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/weather_provider.dart';
import '../constants/app_constants.dart';

/// Konstanta jalur rute aplikasi Jurnal Harian.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String beranda = '/beranda';
  static const String jurnal = '/jurnal';
  static const String jurnalBaru = '/jurnal/baru';
  static const String statistik = '/statistik';
  static const String profil = '/profil';

  static String jurnalDetail(String id) => '/jurnal/$id';
  static String jurnalEdit(String id) => '/jurnal/$id/edit';
}

/// Konfigurasi `go_router` lengkap dengan auth guard serta sinkronisasi
/// otomatis antara [AuthProvider], [JournalProvider], [ThemeProvider], dan
/// [WeatherProvider].
class AppRouter {
  AppRouter({
    required this.authProvider,
    required this.journalProvider,
    required this.themeProvider,
    required this.weatherProvider,
  }) {
    authProvider.addListener(_onAuthOrSplashChanged);
    _syncDependentProviders();
    router = _buildRouter();

    _splashTimer = Timer(const Duration(seconds: 5), () {
      _splashCompleted = true;
      _routerNotifier.notify();
    });
  }

  final AuthProvider authProvider;
  final JournalProvider journalProvider;
  final ThemeProvider themeProvider;
  final WeatherProvider weatherProvider;

  late final GoRouter router;
  final _RouterRefreshNotifier _routerNotifier = _RouterRefreshNotifier();
  Timer? _splashTimer;
  bool _splashCompleted = false;

  String? _lastSyncedUid;
  String? _lastSyncedNuansa;
  String? _lastSyncedCity;
  double? _lastSyncedLat;
  double? _lastSyncedLon;

  void _onAuthOrSplashChanged() {
    _syncDependentProviders();
    _routerNotifier.notify();
  }

  void _syncDependentProviders() {
    final uid = authProvider.uid;
    final profile = authProvider.profile;

    if (uid != _lastSyncedUid) {
      _lastSyncedUid = uid;
      journalProvider.updateUser(uid);
      if (uid == null) {
        _lastSyncedNuansa = null;
        _lastSyncedCity = null;
        _lastSyncedLat = null;
        _lastSyncedLon = null;
      }
    }

    final nuansaKey = profile?.nuansa;
    if (uid != null && nuansaKey != _lastSyncedNuansa) {
      _lastSyncedNuansa = nuansaKey;
      themeProvider.syncFromProfile(profile);
    } else if (uid == null) {
      themeProvider.syncFromProfile(null);
    }

    if (authProvider.isAuthenticated) {
      final targetCity = authProvider.selectedCity;
      final targetLat = authProvider.selectedLat;
      final targetLon = authProvider.selectedLon;

      if (targetCity != _lastSyncedCity ||
          targetLat != _lastSyncedLat ||
          targetLon != _lastSyncedLon) {
        _lastSyncedCity = targetCity;
        _lastSyncedLat = targetLat;
        _lastSyncedLon = targetLon;
        weatherProvider.syncFromProfile(profile);
      }
    }
  }

  GoRouter _buildRouter() {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: _routerNotifier,
      redirect: (context, state) {
        final location = state.matchedLocation;
        final isSplash = location == AppRoutes.splash;
        final isAuthRoute =
            location == AppRoutes.login || location == AppRoutes.register;

        if (!_splashCompleted || authProvider.isInitializing) {
          return isSplash ? null : AppRoutes.splash;
        }

        if (!authProvider.isAuthenticated) {
          return isAuthRoute ? null : AppRoutes.login;
        }

        if (isSplash || isAuthRoute) {
          return AppRoutes.beranda;
        }

        return null;
      },
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashPage(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.register,
          builder: (context, state) => const RegisterPage(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ResponsiveNavigationShell(
              navigationShell: navigationShell,
            );
          },
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.beranda,
                  builder: (context, state) => const HomePage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.jurnal,
                  builder: (context, state) => const JournalListPage(),
                  routes: <RouteBase>[
                    GoRoute(
                      path: 'baru',
                      builder: (context, state) => const JournalFormPage(),
                    ),
                    GoRoute(
                      path: ':id',
                      builder: (context, state) {
                        final entryId = state.pathParameters['id'] ?? '';
                        return JournalDetailPage(entryId: entryId);
                      },
                      routes: <RouteBase>[
                        GoRoute(
                          path: 'edit',
                          builder: (context, state) {
                            final entryId = state.pathParameters['id'] ?? '';
                            return JournalFormPage(entryId: entryId);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.statistik,
                  builder: (context, state) => const MoodStatsPage(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.profil,
                  builder: (context, state) => const ProfileSettingsPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  void dispose() {
    _splashTimer?.cancel();
    authProvider.removeListener(_onAuthOrSplashChanged);
    _routerNotifier.dispose();
    router.dispose();
  }
}

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

class _NavDestinationItem {
  const _NavDestinationItem({
    required this.label,
    required this.compactLabel,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final String compactLabel;
  final IconData icon;
  final IconData selectedIcon;
}

/// Shell navigasi responsif:
/// - Layar `< 600 px`: menggunakan [NavigationBar] di bawah.
/// - Layar `>= 600 px`: menggunakan [NavigationRail] di samping kiri.
class ResponsiveNavigationShell extends StatelessWidget {
  const ResponsiveNavigationShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  static const List<_NavDestinationItem> _destinations =
  <_NavDestinationItem>[
    _NavDestinationItem(
      label: 'Beranda',
      compactLabel: 'Beranda',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    _NavDestinationItem(
      label: 'Daftar Jurnal',
      compactLabel: 'Jurnal',
      icon: Icons.menu_book_outlined,
      selectedIcon: Icons.menu_book_rounded,
    ),
    _NavDestinationItem(
      label: 'Statistik Mood',
      compactLabel: 'Statistik',
      icon: Icons.insights_outlined,
      selectedIcon: Icons.insights_rounded,
    ),
    _NavDestinationItem(
      label: 'Profil & Pengaturan',
      compactLabel: 'Profil',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ];

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTabletOrDesktop =
            constraints.maxWidth >= AppConstants.tabletBreakpoint;

        if (!isTabletOrDesktop) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              destinations: _destinations
                  .map(
                    (item) => NavigationDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.selectedIcon),
                  label: item.compactLabel,
                  tooltip: item.label,
                ),
              )
                  .toList(),
            ),
          );
        }

        final isExtended = constraints.maxWidth >= 960;
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          body: Row(
            children: <Widget>[
              NavigationRail(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _onDestinationSelected,
                extended: isExtended,
                labelType: isExtended
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                leading: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
                  child: isExtended
                      ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.auto_stories_rounded,
                          color: colorScheme.onPrimaryContainer,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        AppConstants.appName,
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  )
                      : Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.auto_stories_rounded,
                      color: colorScheme.onPrimaryContainer,
                      size: 22,
                    ),
                  ),
                ),
                destinations: _destinations
                    .map(
                      (item) => NavigationRailDestination(
                    icon: Icon(item.icon),
                    selectedIcon: Icon(item.selectedIcon),
                    label: Text(item.label),
                  ),
                )
                    .toList(),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: navigationShell),
            ],
          ),
        );
      },
    );
  }
}