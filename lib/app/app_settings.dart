import 'package:flutter/widgets.dart';

import '../platform/storage/key_value_store.dart';

/// 整套合集的外观、语言、音量和震动。
///
/// 游戏不直接改这些字段。音频总线按这里的值计算实际音量，
/// 触觉入口按这里的开关决定是否触达系统。
/// 每次成功修改都会 [notifyListeners]，并写入本地存储。
class AppSettings extends ChangeNotifier {
  /// 读取已保存的值。
  ///
  /// 没有外观记录时跟随系统。没有语言记录时跟随设备。
  /// 静音缺省为关，震动缺省为开，三路音量缺省为 1。
  AppSettings(this._store)
    : themeMode = _normalizeTheme(_store.getString(themeKey)),
      languageCode = _normalize(_store.getString(localeKey)),
      muted = _store.getBool(mutedKey) ?? false,
      hapticsEnabled = _store.getBool(hapticsKey) ?? true,
      master = _store.getDouble(masterKey) ?? 1,
      music = _store.getDouble(musicKey) ?? 1,
      sfx = _store.getDouble(sfxKey) ?? 1;

  /// 外观。未写入表示跟随系统。
  static const themeKey = 'theme.mode';

  /// 已保存的语言码。未写入表示跟随设备。
  static const localeKey = 'locale';

  /// 是否静音。
  static const mutedKey = 'audio.muted';

  /// 是否开启震动。
  static const hapticsKey = 'haptics.enabled';

  /// 主音量，取值 0 到 1。
  static const masterKey = 'audio.master';

  /// 音乐音量，取值 0 到 1。生效时与主音量相乘。
  static const musicKey = 'audio.music';

  /// 音效音量，取值 0 到 1。生效时与主音量相乘。
  static const sfxKey = 'audio.sfx';

  final KeyValueStore _store;

  /// 外观。`light` 为浅色，`dark` 为深色，`null` 跟随系统。
  String? themeMode;

  /// 语言码。`null` 表示跟随设备语言。
  String? languageCode;

  /// 为真时音乐和音效的实际输出为 0，各音量滑条的值保持不变。
  bool muted;

  /// 为真时游戏可以请求震动。设备不支持时调用仍然安全，只是没有反馈。
  bool hapticsEnabled;

  /// 主音量，取值 0 到 1。
  double master;

  /// 音乐音量，取值 0 到 1。
  double music;

  /// 音效音量，取值 0 到 1。
  double sfx;

  /// 交给应用 `locale` 的语言。跟随设备时返回 `null`。
  Locale? get locale {
    final code = languageCode;
    if (code == null) {
      return null;
    }
    return Locale(code);
  }

  /// 保存外观，写入完成后再通知监听者。
  ///
  /// [mode] 为 `light` 或 `dark`。其它值（含 `null`）删除记录，改回跟随系统。
  /// 界面在存储结束后才刷新。
  Future<void> setThemeMode(String? mode) async {
    themeMode = _normalizeTheme(mode);
    final next = themeMode;
    if (next == null) {
      await _store.remove(themeKey);
    } else {
      await _store.setString(themeKey, next);
    }
    notifyListeners();
  }

  /// 保存语言，写入完成后再通知监听者。
  ///
  /// [code] 为 `null` 或空字符串时删除已存语言，改回跟随设备。
  /// 界面在存储结束后才刷新。
  Future<void> setLanguage(String? code) async {
    languageCode = _normalize(code);
    final next = languageCode;
    if (next == null) {
      await _store.remove(localeKey);
    } else {
      await _store.setString(localeKey, next);
    }
    notifyListeners();
  }

  /// 保存静音开关。先通知界面，再写入存储。
  Future<void> setMuted(bool value) async {
    muted = value;
    notifyListeners();
    await _store.setBool(mutedKey, value);
  }

  /// 保存震动开关。先通知界面，再写入存储。
  Future<void> setHapticsEnabled(bool value) async {
    hapticsEnabled = value;
    notifyListeners();
    await _store.setBool(hapticsKey, value);
  }

  /// 把主音量限制到 0 到 1 后保存。先通知界面，再写入存储。
  Future<void> setMaster(double value) async {
    master = value.clamp(0, 1).toDouble();
    notifyListeners();
    await _store.setDouble(masterKey, master);
  }

  /// 把音乐音量限制到 0 到 1 后保存。先通知界面，再写入存储。
  Future<void> setMusic(double value) async {
    music = value.clamp(0, 1).toDouble();
    notifyListeners();
    await _store.setDouble(musicKey, music);
  }

  /// 把音效音量限制到 0 到 1 后保存。先通知界面，再写入存储。
  Future<void> setSfx(double value) async {
    sfx = value.clamp(0, 1).toDouble();
    notifyListeners();
    await _store.setDouble(sfxKey, sfx);
  }

  /// `light` 与 `dark` 原样保留，其余都表示跟随系统。
  static String? _normalizeTheme(String? mode) {
    return switch (mode) {
      'light' || 'dark' => mode,
      _ => null,
    };
  }

  /// 空字符串与 `null` 同样表示跟随设备。
  static String? _normalize(String? code) {
    if (code == null || code.isEmpty) {
      return null;
    }
    return code;
  }
}
