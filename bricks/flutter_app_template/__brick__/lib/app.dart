import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:{{package_name}}/core/di/app_providers.dart';
import 'package:{{package_name}}/core/localization/locale_provider.dart';
import 'package:{{package_name}}/core/router/app_router.dart';
import 'package:{{package_name}}/l10n/generated/app_localizations.dart';
import 'package:{{package_name}}/shared/themes/app_theme.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeNotifierProvider);
    final currentLocale = ref.watch(currentLocaleProvider);
    final supportedLocales = ref.watch(supportedLocalesProvider);

    return MaterialApp.router(
      title: '{{app_name}}',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      themeMode: themeMode.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      locale: currentLocale,
      supportedLocales: supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      onGenerateTitle: (context) => AppLocalizations.of(context)?.appTitle ?? '{{app_name}}',
    );
  }
}