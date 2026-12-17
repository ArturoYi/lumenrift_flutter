import 'package:flutter/widgets.dart';

import 'catalog_view.dart';
import 'catalog_view_model.dart';

export 'catalog_view.dart' show CatalogGameTile;

/// 游戏目录。
///
/// 筛选放在 [CatalogViewModel]。视图只负责把当前筛选画出来。
class CatalogPage extends StatelessWidget {
  /// 路由 `/` 使用这一页。
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) => const CatalogView();
}
