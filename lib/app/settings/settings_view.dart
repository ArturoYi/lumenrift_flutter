import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../lumen_theme.dart';
import 'settings_view_model.dart';

/// 设置页的视图。只通过 [SettingsViewModel] 读写。
class SettingsView extends ConsumerWidget {
  /// 由 [SettingsPage] 放在 ViewModel 下面。
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsViewModelProvider);
    final commands = ref.read(settingsViewModelProvider.notifier);
    final l10n = AppLocalizations.of(context);
    final section = LumenText.of(context).section;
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
              commands.setThemeMode(null);
            },
          ),
          _ChoiceTile(
            label: l10n.appearanceLight,
            selected: settings.themeMode == 'light',
            onTap: () {
              commands.setThemeMode('light');
            },
          ),
          _ChoiceTile(
            label: l10n.appearanceDark,
            selected: settings.themeMode == 'dark',
            onTap: () {
              commands.setThemeMode('dark');
            },
          ),
          const SizedBox(height: 24),
          Text(l10n.language, style: section),
          const SizedBox(height: 8),
          _ChoiceTile(
            label: l10n.languageSystem,
            selected: settings.languageCode == null,
            onTap: () {
              commands.setLanguage(null);
            },
          ),
          _ChoiceTile(
            label: l10n.languageZh,
            selected: settings.languageCode == 'zh',
            onTap: () {
              commands.setLanguage('zh');
            },
          ),
          _ChoiceTile(
            label: l10n.languageEn,
            selected: settings.languageCode == 'en',
            onTap: () {
              commands.setLanguage('en');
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
              commands.setMuted(value);
            },
          ),
          _VolumeSlider(
            label: l10n.masterVolume,
            value: settings.master,
            onChanged: (value) {
              commands.setMaster(value);
            },
          ),
          _VolumeSlider(
            label: l10n.musicVolume,
            value: settings.music,
            onChanged: (value) {
              commands.setMusic(value);
            },
          ),
          _VolumeSlider(
            label: l10n.sfxVolume,
            value: settings.sfx,
            onChanged: (value) {
              commands.setSfx(value);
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
              commands.setHapticsEnabled(value);
            },
          ),
        ],
      ),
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
        Text(label, style: LumenText.of(context).detail),
        Slider(value: value, onChanged: onChanged),
      ],
    );
  }
}
