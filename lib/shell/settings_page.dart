import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_scope.dart';

/// 外观、语言、音量和震动设置。
///
/// 修改立即写入共享的应用设置，本页通过其监听刷新。
/// 外观和语言都可以跟随系统。静音只把输出压到 0，不改三路音量。
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final section = TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        );
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settings)),
          body: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(l10n.appearance, style: section),
              const SizedBox(height: 8),
              _ChoiceTile(
                label: l10n.appearanceSystem,
                selected: settings.themeMode == null,
                onTap: () {
                  settings.setThemeMode(null);
                },
              ),
              _ChoiceTile(
                label: l10n.appearanceLight,
                selected: settings.themeMode == 'light',
                onTap: () {
                  settings.setThemeMode('light');
                },
              ),
              _ChoiceTile(
                label: l10n.appearanceDark,
                selected: settings.themeMode == 'dark',
                onTap: () {
                  settings.setThemeMode('dark');
                },
              ),
              const SizedBox(height: 24),
              Text(l10n.language, style: section),
              const SizedBox(height: 8),
              _ChoiceTile(
                label: l10n.languageSystem,
                selected: settings.languageCode == null,
                onTap: () {
                  settings.setLanguage(null);
                },
              ),
              _ChoiceTile(
                label: l10n.languageZh,
                selected: settings.languageCode == 'zh',
                onTap: () {
                  settings.setLanguage('zh');
                },
              ),
              _ChoiceTile(
                label: l10n.languageEn,
                selected: settings.languageCode == 'en',
                onTap: () {
                  settings.setLanguage('en');
                },
              ),
              const SizedBox(height: 24),
              Text(l10n.audioSection, style: section),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.muted),
                value: settings.muted,
                onChanged: (value) {
                  settings.setMuted(value);
                },
              ),
              _VolumeSlider(
                label: l10n.masterVolume,
                value: settings.master,
                onChanged: (value) {
                  settings.setMaster(value);
                },
              ),
              _VolumeSlider(
                label: l10n.musicVolume,
                value: settings.music,
                onChanged: (value) {
                  settings.setMusic(value);
                },
              ),
              _VolumeSlider(
                label: l10n.sfxVolume,
                value: settings.sfx,
                onChanged: (value) {
                  settings.setSfx(value);
                },
              ),
              const SizedBox(height: 24),
              Text(l10n.hapticsSection, style: section),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.hapticsEnabled),
                value: settings.hapticsEnabled,
                onChanged: (value) {
                  settings.setHapticsEnabled(value);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 一行可点的选项。选中时在行尾显示勾。
class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 48,
      title: Text(label),
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: onTap,
    );
  }
}

/// 带标签的音量滑条。取值 0 到 1，拖动过程中持续写回。
class _VolumeSlider extends StatelessWidget {
  const _VolumeSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        Slider(value: value, onChanged: onChanged),
      ],
    );
  }
}
