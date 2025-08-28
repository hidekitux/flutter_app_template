import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:{{package_name}}/core/di/app_providers.dart';
import 'package:{{package_name}}/core/localization/locale_extensions.dart';
import 'package:{{package_name}}/core/localization/locale_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeNotifierProvider);
    final currentLocale = ref.watch(currentLocaleProvider);
    final supportedLocales = ref.watch(supportedLocalesProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.settings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          _SectionHeader(title: context.l10n.theme),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette),
                  title: Text(context.l10n.theme),
                  subtitle: Text(_getThemeLabel(context, themeMode)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    _showThemeDialog(context, ref);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionHeader(title: context.l10n.language),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(context.l10n.language),
                  subtitle: Text(context.currentLanguageName),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    _showLanguageDialog(context, ref, currentLocale, supportedLocales);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionHeader(title: context.l10n.notifications),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications),
                  title: Text(context.l10n.notifications),
                  value: true,
                  onChanged: (value) {
                    // TODO: 通知設定の実装
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionHeader(title: context.l10n.about),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info),
                  title: Text(context.l10n.version('1.0.0')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip),
                  title: Text(context.l10n.privacyPolicy),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: プライバシーポリシー画面への遷移
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description),
                  title: Text(context.l10n.termsOfService),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // TODO: 利用規約画面への遷移
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: Text(
                context.l10n.logout,
                style: const TextStyle(color: Colors.red),
              ),
              onTap: () {
                _showLogoutDialog(context);
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          switch (index) {
            case 0:
              context.go('/');
            case 1:
              context.go('/profile');
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: context.l10n.appTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: context.l10n.profile,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: context.l10n.settings,
          ),
        ],
      ),
    );
  }
  
  String _getThemeLabel(BuildContext context, ThemeModeEnum themeMode) {
    switch (themeMode) {
      case ThemeModeEnum.system:
        return context.l10n.systemTheme;
      case ThemeModeEnum.light:
        return context.l10n.lightMode;
      case ThemeModeEnum.dark:
        return context.l10n.darkMode;
    }
  }
  
  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.theme),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ThemeModeEnum.values.map((theme) {
            return RadioListTile<ThemeModeEnum>(
              title: Text(_getThemeLabel(context, theme)),
              value: theme,
              groupValue: ref.read(themeModeNotifierProvider),
              onChanged: (value) {
                if (value != null) {
                  ref.read(themeModeNotifierProvider.notifier).setThemeMode(value);
                  Navigator.of(dialogContext).pop();
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.cancel),
          ),
        ],
      ),
    );
  }
  
  void _showLanguageDialog(
    BuildContext context,
    WidgetRef ref,
    Locale? currentLocale,
    List<Locale> supportedLocales,
  ) {
    final deviceLocale = View.of(context).platformDispatcher.locale;
    final effectiveLocale = currentLocale ?? deviceLocale;
    
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.language),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final locale in supportedLocales)
              RadioListTile<Locale>(
                title: Text(_getLanguageDisplayName(locale)),
                value: locale,
                groupValue: effectiveLocale,
                onChanged: (value) {
                  if (value != null) {
                    ref.read(localeNotifierProvider.notifier).setLocale(value);
                    Navigator.of(dialogContext).pop();
                  }
                },
              ),
            RadioListTile<Locale?>(
              title: Text(context.l10n.systemTheme),
              subtitle: Text(_getLanguageDisplayName(deviceLocale)),
              value: null,
              groupValue: currentLocale,
              onChanged: (value) {
                ref.read(localeNotifierProvider.notifier).clearLocale();
                Navigator.of(dialogContext).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.cancel),
          ),
        ],
      ),
    );
  }
  
  String _getLanguageDisplayName(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return 'English';
      case 'ja':
        return '日本語';
      default:
        return locale.languageCode;
    }
  }
  
  void _showLogoutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.logout),
        content: Text(context.l10n.confirmDelete),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.go('/');
            },
            child: Text(
              context.l10n.logout,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  
  final String title;
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}