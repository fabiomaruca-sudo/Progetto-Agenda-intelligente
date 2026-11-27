// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get impostazioni => 'Settings';

  @override
  String get tema => 'Theme';

  @override
  String get chiaro => 'Light';

  @override
  String get scuro => 'Dark';

  @override
  String get defaultValue => 'Default';

  @override
  String get lingua => 'Language';

  @override
  String get accessibilita => 'Accessibility';

  @override
  String get daltonia => 'Color blindness';

  @override
  String get nessuna => 'None';

  @override
  String get protanopia => 'Protanopia';

  @override
  String get deuteranopia => 'Deuteranopia';

  @override
  String get tritanopia => 'Tritanopia';

  @override
  String get contrasto => 'Contrast';

  @override
  String get basso => 'Low';

  @override
  String get alto => 'High';

  @override
  String get salvaImpostazioni => 'Save settings';
}
