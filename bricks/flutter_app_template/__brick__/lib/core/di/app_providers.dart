import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:{{package_name}}/features/auth/presentation/screens/login_screen.dart';
import 'package:{{package_name}}/features/profile/presentation/screens/profile_screen.dart';
import 'package:{{package_name}}/features/settings/presentation/screens/settings_screen.dart';

part 'app_providers.g.dart';

@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(SharedPreferencesRef ref) {
  throw UnimplementedError();
}

@Riverpod(keepAlive: true)
GoRouter router(RouterRef ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}

@riverpod
class ThemeModeNotifier extends _$ThemeModeNotifier {
  @override
  ThemeModeEnum build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedTheme = prefs.getString('theme_mode') ?? 'system';
    return ThemeModeEnum.values.firstWhere(
      (mode) => mode.name == savedTheme,
      orElse: () => ThemeModeEnum.system,
    );
  }

  Future<void> setThemeMode(ThemeModeEnum mode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString('theme_mode', mode.name);
    state = mode;
  }
}

enum ThemeModeEnum {
  system(ThemeMode.system),
  light(ThemeMode.light),
  dark(ThemeMode.dark);

  const ThemeModeEnum(this.themeMode);

  final ThemeMode themeMode;
}