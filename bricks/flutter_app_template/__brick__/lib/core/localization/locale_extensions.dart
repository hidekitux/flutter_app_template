import 'package:flutter/material.dart';
import 'package:{{package_name}}/l10n/generated/app_localizations.dart';

extension LocalizationExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
  
  bool get isJapanese {
    final locale = Localizations.localeOf(this);
    return locale.languageCode == 'ja';
  }
  
  bool get isEnglish {
    final locale = Localizations.localeOf(this);
    return locale.languageCode == 'en';
  }
  
  String get currentLanguageName {
    final locale = Localizations.localeOf(this);
    switch (locale.languageCode) {
      case 'ja':
        return '日本語';
      case 'en':
        return 'English';
      default:
        return locale.languageCode;
    }
  }
}

extension DateTimeLocalization on DateTime {
  String toLocalizedString(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));
    
    final date = DateTime(year, month, day);
    
    if (date == today) {
      return context.l10n.today;
    } else if (date == yesterday) {
      return context.l10n.yesterday;
    } else if (date == tomorrow) {
      return context.l10n.tomorrow;
    } else {
      return context.l10n.dateFormat(this);
    }
  }
  
  String toLocalizedTimeString(BuildContext context) {
    return context.l10n.timeFormat(this);
  }
}