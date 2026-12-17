import 'package:flutter/widgets.dart';

import 'play_view.dart';
import 'play_view_model.dart';

/// 一局游戏的页面。
///
/// 按 [gameId] 交给 [PlayViewModel] 查找模块并预载音频。
/// 未知的 id 仍会打开这一页，由视图显示缺失提示。
class PlayPage extends StatelessWidget {
  /// 路由 `/play/:gameId` 中的游戏 id。
  const PlayPage({super.key, required this.gameId});

  /// 要打开的游戏 id。
  final String gameId;

  @override
  Widget build(BuildContext context) => PlayView(gameId: gameId);
}
