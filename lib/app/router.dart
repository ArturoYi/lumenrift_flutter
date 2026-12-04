import 'package:go_router/go_router.dart';

import '../shell/catalog_page.dart';
import '../shell/play_page.dart';
import '../shell/settings_page.dart';

/// 创建壳层路由。
///
/// `/` 是游戏目录，`/settings` 是外观、语言、音量和震动，`/play/:gameId` 进入对应游戏。
/// 未知的 `gameId` 仍会打开 [PlayPage]，由页面显示缺失提示。
GoRouter buildRouter() {
  return GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => const CatalogPage()),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/play/:gameId',
        builder: (context, state) {
          return PlayPage(gameId: state.pathParameters['gameId']!);
        },
      ),
    ],
  );
}
