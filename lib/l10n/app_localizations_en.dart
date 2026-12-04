// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lumenrift-Flutter';

  @override
  String get catalogEmptyTitle => 'No games yet';

  @override
  String get catalogEmptyBody => 'A game shows up here after it is registered.';

  @override
  String get settings => 'Settings';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSystem => 'System';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageZh => '中文';

  @override
  String get languageEn => 'English';

  @override
  String get audioSection => 'Audio';

  @override
  String get muted => 'Mute';

  @override
  String get masterVolume => 'Master';

  @override
  String get musicVolume => 'Music';

  @override
  String get sfxVolume => 'Effects';

  @override
  String get hapticsSection => 'Feedback';

  @override
  String get hapticsEnabled => 'Vibration';

  @override
  String get playMissing => 'That game could not be found';

  @override
  String get playLoading => 'Getting ready';
}
