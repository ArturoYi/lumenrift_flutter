import 'game_module.dart';
import 'rift/rift_module.dart';

/// 已注册游戏的列表。
///
/// 目录页按 [modules] 的顺序展示。查找按 [GameModule.id] 精确匹配，
/// 不处理大小写或别名。
class GameCatalog {
  /// [modules] 的顺序就是目录页的展示顺序。
  const GameCatalog([this.modules = const []]);

  /// 按注册顺序排列的模块。
  final List<GameModule> modules;

  /// 按 [id] 查找模块。没有匹配时返回 `null`。
  GameModule? find(String id) {
    for (final module in modules) {
      if (module.id == id) {
        return module;
      }
    }
    return null;
  }
}

/// 在这里构造要上架的游戏。各模块的 [GameModule.id] 不能重复。
const gameCatalog = GameCatalog([RiftModule()]);
