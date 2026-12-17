import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'app_providers.dart';
import 'app_scope.dart';
import 'lumen_theme.dart';
import 'router.dart';
import 'splash/splash_page.dart';

/// 应用根组件。
///
/// 监听 [AppDependencies.settings]，外观、语言或音量变化时重建 [MaterialApp]。
/// 首次启动先显示 [SplashPage]，此时不挂路由页面。
/// 已经启动过则直接进入路由。
/// 停留结束或点按进入后，才把路由页面放进树里。
/// 路由在首次创建状态时生成，与本组件一起释放。
/// [ProviderScope] 与本组件同寿命，设置变化时只更新依赖，不重建容器。
class LumenriftApp extends StatefulWidget {
  const LumenriftApp({super.key, required this.dependencies});

  /// 本进程持有的设置、音频、触觉、进度、启动记录和目录。由应用入口注入。
  final AppDependencies dependencies;

  @override
  State<LumenriftApp> createState() => _LumenriftAppState();
}

class _LumenriftAppState extends State<LumenriftApp> {
  late final _router = buildRouter();

  /// 首次启动为真，显示启动页。已经记下启动后为假。
  var _booting = true;

  /// 离开启动页，并记为已经启动过。重复调用不再重建。
  void _finishBoot() {
    if (!_booting) {
      return;
    }
    setState(() => _booting = false);
    unawaited(widget.dependencies.launch.write());
  }

  @override
  void initState() {
    super.initState();
    _booting = widget.dependencies.launch.read();
    widget.dependencies.settings.addListener(_onSettings);
  }

  @override
  void dispose() {
    widget.dependencies.settings.removeListener(_onSettings);
    _router.dispose();
    widget.dependencies.dispose();
    super.dispose();
  }

  /// 设置变化后整棵应用重建，让外观、语言和依赖这些值的界面立刻更新。
  void _onSettings() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final settings = widget.dependencies.settings;
    return ProviderScope(
      overrides: [
        appDependenciesProvider.overrideWithValue(widget.dependencies),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'PlayDash',
        theme: buildLumenTheme(Brightness.light),
        darkTheme: buildLumenTheme(Brightness.dark),
        themeMode: switch (settings.themeMode) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
        locale: settings.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        // 只比较语言码：zh_CN 落到 zh。没有对应语言时使用中文。
        localeResolutionCallback: (locale, supported) {
          for (final item in supported) {
            if (item.languageCode == locale?.languageCode) {
              return item;
            }
          }
          return const Locale('zh');
        },
        routerConfig: _router,
        builder: (context, child) {
          if (widget.dependencies.launch.read() && _booting) {
            widget.dependencies.launch.write();
            return SplashPage(onDone: _finishBoot);
          }
          return child ?? const SizedBox.shrink();
        },
      ),
    );
  }
}
