import 'package:flutter/widgets.dart';

import '../app_settings.dart';
import 'settings_view.dart';
import 'settings_view_model.dart';

/// 外观、语言、音量和震动设置。
///
/// 修改写入共享的 [AppSettings]。视图通过 [SettingsViewModel] 读写。
class SettingsPage extends StatelessWidget {
  /// 路由 `/settings` 使用这一页。
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsView();
}
