import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'locale_provider.g.dart';

@Riverpod(keepAlive: true)
class LocaleNotifier extends _$LocaleNotifier {
  static const String _localeKey = 'app_locale';
  
  @override
  Locale? build() {
    _loadLocale();
    return null;
  }
  
  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final localeCode = prefs.getString(_localeKey);
    
    if (localeCode != null) {
      final parts = localeCode.split('_');
      if (parts.length == 2) {
        state = Locale(parts[0], parts[1]);
      } else {
        state = Locale(localeCode);
      }
    }
  }
  
  Future<void> setLocale(Locale locale) async {
    state = locale;
    
    final prefs = await SharedPreferences.getInstance();
    final localeCode = locale.countryCode != null
        ? '${locale.languageCode}_${locale.countryCode}'
        : locale.languageCode;
    await prefs.setString(_localeKey, localeCode);
  }
  
  Future<void> clearLocale() async {
    state = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_localeKey);
  }
}

@riverpod
List<Locale> supportedLocales(SupportedLocalesRef ref) {
  return const [
    Locale('en', 'US'),
    Locale('ja', 'JP'),
  ];
}

@riverpod
Locale? currentLocale(CurrentLocaleRef ref) {
  return ref.watch(localeNotifierProvider);
}