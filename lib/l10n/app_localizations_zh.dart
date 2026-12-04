// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Lumenrift-Flutter';

  @override
  String get catalogEmptyTitle => '还没有游戏';

  @override
  String get catalogEmptyBody => '注册一款游戏后，会显示在这里。';

  @override
  String get settings => '设置';

  @override
  String get appearance => '外观';

  @override
  String get appearanceSystem => '跟随系统';

  @override
  String get appearanceLight => '浅色';

  @override
  String get appearanceDark => '深色';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageZh => '中文';

  @override
  String get languageEn => 'English';

  @override
  String get audioSection => '音频';

  @override
  String get muted => '静音';

  @override
  String get masterVolume => '总音量';

  @override
  String get musicVolume => '音乐';

  @override
  String get sfxVolume => '音效';

  @override
  String get hapticsSection => '反馈';

  @override
  String get hapticsEnabled => '震动';

  @override
  String get playMissing => '没有找到这款游戏';

  @override
  String get playLoading => '正在准备';
}
