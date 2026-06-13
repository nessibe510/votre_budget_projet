import 'package:flutter/material.dart';
import '../localization/app_localizations.dart';

class DateHelper {
  static const _monthsFr = [
    'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
  ];
  static const _monthsAr = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
  ];
  static const _monthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  static List<String> _months(String lang) {
    switch (lang) {
      case 'ar':
        return _monthsAr;
      case 'en':
        return _monthsEn;
      default:
        return _monthsFr;
    }
  }

  /// "12 Avril 2026" selon la langue.
  static String full(DateTime d, String lang) {
    return '${d.day} ${_months(lang)[d.month - 1]} ${d.year}';
  }

  /// Étiquette relative : Aujourd'hui / Hier / date complète.
  static String relativeLabel(DateTime date, BuildContext context) {
    final loc = AppLocalizations.of(context);
    final lang = loc.locale.languageCode;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    final diff = today.difference(d).inDays;
    if (diff == 0) return loc.t('today');
    if (diff == 1) return loc.t('yesterday');
    return full(date, lang);
  }
}
