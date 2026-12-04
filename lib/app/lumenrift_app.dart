import 'package:lumenrift_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'lumen_theme.dart';
import 'router.dart';

/// 应用根组件。
///
/// 监听 [AppDependencies.settings]，外观、语言或音量变化时重建 [MaterialApp]。
/// 路由在首次创建状态时生成，与本组件一起释放。
/// 依赖通过 [AppScope] 放在路由页面之上，使各个页面都能 [AppScope.of]。
class LumenriftApp extends StatefulWidget {
  const LumenriftApp({super.key, required this.dependencies});

  /// 本进程持有的设置、音频、触觉、进度和目录。由应用入口注入。
  final AppDependencies dependencies;

  @override
  State<LumenriftApp> createState() => _LumenriftAppState();
}

class _LumenriftAppState extends State<LumenriftApp> {
  late final _router = buildRouter();

  @override
  void initState() {
    super.initState();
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
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Lumenrift-Flutter',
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
        return AppScope(
          dependencies: widget.dependencies,
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
