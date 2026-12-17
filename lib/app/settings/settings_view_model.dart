import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_providers.dart';
import '../app_settings.dart';

/// 设置页的快照。离开路由后取消对 [AppSettings] 的监听。
final settingsViewModelProvider =
    NotifierProvider.autoDispose<SettingsViewModel, SettingsModel>(
      SettingsViewModel.new,
    );

/// 设置页展示用的一份快照。
///
/// 字段来自共享的 [AppSettings]。每次它通知时另建一份，界面才会刷新。
class SettingsModel {
  /// 从 [settings] 抄下当前值。
  SettingsModel.from(AppSettings settings)
    : themeMode = settings.themeMode,
      languageCode = settings.languageCode,
      muted = settings.muted,
      hapticsEnabled = settings.hapticsEnabled,
      master = settings.master,
      music = settings.music,
      sfx = settings.sfx;

  /// 外观。`light`、`dark`，或 `null` 表示跟随系统。
  final String? themeMode;

  /// 语言码。`null` 表示跟随设备。
  final String? languageCode;

  /// 是否静音。
  final bool muted;

  /// 是否开启震动。
  final bool hapticsEnabled;

  /// 主音量，取值 0 到 1。
  final double master;

  /// 音乐音量，取值 0 到 1。
  final double music;

  /// 音效音量，取值 0 到 1。
  final double sfx;
}

/// 设置页的 ViewModel。
///
/// 模型是共享的 [AppSettings]。这一页只转发读写。
/// 离开页面时取消监听，不释放 [AppSettings] 本身。
class SettingsViewModel extends Notifier<SettingsModel> {
  late AppSettings _settings;

  @override
  SettingsModel build() {
    _settings = ref.read(appDependenciesProvider).settings;
    void publish() {
      if (!ref.mounted) {
        return;
      }
      state = SettingsModel.from(_settings);
    }

    _settings.addListener(publish);
    ref.onDispose(() => _settings.removeListener(publish));
    return SettingsModel.from(_settings);
  }

  /// 保存外观。`null` 改回跟随系统。
  Future<void> setThemeMode(String? mode) {
    return _settings.setThemeMode(mode);
  }

  /// 保存语言。`null` 改回跟随设备。
  Future<void> setLanguage(String? code) {
    return _settings.setLanguage(code);
  }

  /// 保存静音开关。
  Future<void> setMuted(bool value) {
    return _settings.setMuted(value);
  }

  /// 保存震动开关。
  Future<void> setHapticsEnabled(bool value) {
    return _settings.setHapticsEnabled(value);
  }

  /// 保存主音量。
  Future<void> setMaster(double value) {
    return _settings.setMaster(value);
  }

  /// 保存音乐音量。
  Future<void> setMusic(double value) {
    return _settings.setMusic(value);
  }

  /// 保存音效音量。
  Future<void> setSfx(double value) {
    return _settings.setSfx(value);
  }
}
