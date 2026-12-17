import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'PlayDash'**
  String get appTitle;

  /// No description provided for @splashCaption.
  ///
  /// In zh, this message translates to:
  /// **'同一束光下的小游戏。'**
  String get splashCaption;

  /// No description provided for @splashEnter.
  ///
  /// In zh, this message translates to:
  /// **'进入'**
  String get splashEnter;

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In zh, this message translates to:
  /// **'还没有游戏'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyBody.
  ///
  /// In zh, this message translates to:
  /// **'注册一款游戏后，会显示在这里。'**
  String get catalogEmptyBody;

  /// No description provided for @settings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settings;

  /// No description provided for @appearance.
  ///
  /// In zh, this message translates to:
  /// **'外观'**
  String get appearance;

  /// No description provided for @appearanceSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get appearanceDark;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get languageSystem;

  /// No description provided for @languageZh.
  ///
  /// In zh, this message translates to:
  /// **'中文'**
  String get languageZh;

  /// No description provided for @languageEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @audioSection.
  ///
  /// In zh, this message translates to:
  /// **'音频'**
  String get audioSection;

  /// No description provided for @muted.
  ///
  /// In zh, this message translates to:
  /// **'静音'**
  String get muted;

  /// No description provided for @masterVolume.
  ///
  /// In zh, this message translates to:
  /// **'总音量'**
  String get masterVolume;

  /// No description provided for @musicVolume.
  ///
  /// In zh, this message translates to:
  /// **'音乐'**
  String get musicVolume;

  /// No description provided for @sfxVolume.
  ///
  /// In zh, this message translates to:
  /// **'音效'**
  String get sfxVolume;

  /// No description provided for @hapticsSection.
  ///
  /// In zh, this message translates to:
  /// **'反馈'**
  String get hapticsSection;

  /// No description provided for @hapticsEnabled.
  ///
  /// In zh, this message translates to:
  /// **'震动'**
  String get hapticsEnabled;

  /// No description provided for @playMissing.
  ///
  /// In zh, this message translates to:
  /// **'没有找到这款游戏'**
  String get playMissing;

  /// No description provided for @playLoading.
  ///
  /// In zh, this message translates to:
  /// **'正在准备'**
  String get playLoading;

  /// No description provided for @catalogFilterEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这个分类还没有游戏'**
  String get catalogFilterEmpty;

  /// No description provided for @catalogFacetEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无游戏'**
  String get catalogFacetEmpty;

  /// No description provided for @catalogAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get catalogAll;

  /// No description provided for @catalogAxisPlay.
  ///
  /// In zh, this message translates to:
  /// **'玩法'**
  String get catalogAxisPlay;

  /// No description provided for @catalogAxisSetting.
  ///
  /// In zh, this message translates to:
  /// **'题材'**
  String get catalogAxisSetting;

  /// No description provided for @catalogAxisAge.
  ///
  /// In zh, this message translates to:
  /// **'分级'**
  String get catalogAxisAge;

  /// No description provided for @catalogAxisPresentation.
  ///
  /// In zh, this message translates to:
  /// **'呈现'**
  String get catalogAxisPresentation;

  /// No description provided for @catalogAxisScale.
  ///
  /// In zh, this message translates to:
  /// **'规模'**
  String get catalogAxisScale;

  /// No description provided for @catalogAxisOrigin.
  ///
  /// In zh, this message translates to:
  /// **'地区'**
  String get catalogAxisOrigin;

  /// No description provided for @catalogAxisNarrative.
  ///
  /// In zh, this message translates to:
  /// **'叙事'**
  String get catalogAxisNarrative;

  /// No description provided for @playAction.
  ///
  /// In zh, this message translates to:
  /// **'动作'**
  String get playAction;

  /// No description provided for @playRpg.
  ///
  /// In zh, this message translates to:
  /// **'RPG'**
  String get playRpg;

  /// No description provided for @playStrategy.
  ///
  /// In zh, this message translates to:
  /// **'策略'**
  String get playStrategy;

  /// No description provided for @playShooter.
  ///
  /// In zh, this message translates to:
  /// **'射击'**
  String get playShooter;

  /// No description provided for @playSimulation.
  ///
  /// In zh, this message translates to:
  /// **'模拟'**
  String get playSimulation;

  /// No description provided for @playPuzzle.
  ///
  /// In zh, this message translates to:
  /// **'解谜'**
  String get playPuzzle;

  /// No description provided for @playSandbox.
  ///
  /// In zh, this message translates to:
  /// **'沙盒'**
  String get playSandbox;

  /// No description provided for @playFighting.
  ///
  /// In zh, this message translates to:
  /// **'格斗'**
  String get playFighting;

  /// No description provided for @playSports.
  ///
  /// In zh, this message translates to:
  /// **'体育'**
  String get playSports;

  /// No description provided for @settingFantasy.
  ///
  /// In zh, this message translates to:
  /// **'奇幻'**
  String get settingFantasy;

  /// No description provided for @settingScience.
  ///
  /// In zh, this message translates to:
  /// **'科幻'**
  String get settingScience;

  /// No description provided for @settingHistorical.
  ///
  /// In zh, this message translates to:
  /// **'历史军事'**
  String get settingHistorical;

  /// No description provided for @settingUrban.
  ///
  /// In zh, this message translates to:
  /// **'都市写实'**
  String get settingUrban;

  /// No description provided for @settingWuxia.
  ///
  /// In zh, this message translates to:
  /// **'武侠仙侠'**
  String get settingWuxia;

  /// No description provided for @settingHorror.
  ///
  /// In zh, this message translates to:
  /// **'恐怖'**
  String get settingHorror;

  /// No description provided for @settingAnime.
  ///
  /// In zh, this message translates to:
  /// **'二次元'**
  String get settingAnime;

  /// No description provided for @settingAbstract.
  ///
  /// In zh, this message translates to:
  /// **'抽象'**
  String get settingAbstract;

  /// No description provided for @ageEveryone.
  ///
  /// In zh, this message translates to:
  /// **'全年龄'**
  String get ageEveryone;

  /// No description provided for @age12.
  ///
  /// In zh, this message translates to:
  /// **'12+'**
  String get age12;

  /// No description provided for @age16.
  ///
  /// In zh, this message translates to:
  /// **'16+'**
  String get age16;

  /// No description provided for @age18.
  ///
  /// In zh, this message translates to:
  /// **'18+'**
  String get age18;

  /// No description provided for @present2d.
  ///
  /// In zh, this message translates to:
  /// **'2D'**
  String get present2d;

  /// No description provided for @presentPixel.
  ///
  /// In zh, this message translates to:
  /// **'像素'**
  String get presentPixel;

  /// No description provided for @present3d.
  ///
  /// In zh, this message translates to:
  /// **'3D'**
  String get present3d;

  /// No description provided for @presentVr.
  ///
  /// In zh, this message translates to:
  /// **'VR / AR'**
  String get presentVr;

  /// No description provided for @presentText.
  ///
  /// In zh, this message translates to:
  /// **'文字'**
  String get presentText;

  /// No description provided for @artFlat.
  ///
  /// In zh, this message translates to:
  /// **'扁平'**
  String get artFlat;

  /// No description provided for @artLine.
  ///
  /// In zh, this message translates to:
  /// **'线描'**
  String get artLine;

  /// No description provided for @scaleAaa.
  ///
  /// In zh, this message translates to:
  /// **'3A'**
  String get scaleAaa;

  /// No description provided for @scaleIndie.
  ///
  /// In zh, this message translates to:
  /// **'独立'**
  String get scaleIndie;

  /// No description provided for @scaleCasual.
  ///
  /// In zh, this message translates to:
  /// **'休闲'**
  String get scaleCasual;

  /// No description provided for @originDomestic.
  ///
  /// In zh, this message translates to:
  /// **'国产'**
  String get originDomestic;

  /// No description provided for @originJapanese.
  ///
  /// In zh, this message translates to:
  /// **'日系'**
  String get originJapanese;

  /// No description provided for @originWestern.
  ///
  /// In zh, this message translates to:
  /// **'欧美'**
  String get originWestern;

  /// No description provided for @narrativeLinear.
  ///
  /// In zh, this message translates to:
  /// **'线性'**
  String get narrativeLinear;

  /// No description provided for @narrativeOpen.
  ///
  /// In zh, this message translates to:
  /// **'开放世界'**
  String get narrativeOpen;

  /// No description provided for @narrativeRogue.
  ///
  /// In zh, this message translates to:
  /// **'Roguelike'**
  String get narrativeRogue;

  /// No description provided for @narrativeEndless.
  ///
  /// In zh, this message translates to:
  /// **'无尽'**
  String get narrativeEndless;

  /// No description provided for @catalogStartGame.
  ///
  /// In zh, this message translates to:
  /// **'开始游戏'**
  String get catalogStartGame;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
