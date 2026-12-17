import 'package:flutter/foundation.dart';

/// 一款游戏在目录里的坐标。
///
/// 玩法、题材、适龄、呈现各自独立。[play] 是主分类，
/// 目录打开时格子上写的就是这一条。
/// 规模与开发主体拆成 [scale]、[origin]、[narrative] 三条，
/// 体量、地区和叙事可以分开筛选。
@immutable
class GameClassification {
  /// 各轴都要有值。没有对应世界观时用 [GameSetting.abstract]。
  const GameClassification({
    required this.play,
    required this.setting,
    required this.age,
    required this.presentation,
    required this.art,
    required this.scale,
    required this.origin,
    required this.narrative,
  });

  /// 玩法机制。商店式目录的主分类。
  final PlayMechanic play;

  /// 题材与设定。
  final GameSetting setting;

  /// 适龄。对应全年龄、12+、16+、18+。
  final AgeRating age;

  /// 呈现技术。
  final GamePresentation presentation;

  /// 美术风格。跟呈现一起出现在格子文案里，不单独占一条筛选轴。
  final GameArt art;

  /// 体量：3A、独立或休闲。
  final GameScale scale;

  /// 开发地区：国产、日系或欧美。
  final GameOrigin origin;

  /// 叙事结构。
  final GameNarrative narrative;

  /// [axis] 上的取值。美术风格不在这条上。
  Object facet(TaxonomyAxis axis) {
    return switch (axis) {
      TaxonomyAxis.play => play,
      TaxonomyAxis.setting => setting,
      TaxonomyAxis.age => age,
      TaxonomyAxis.presentation => presentation,
      TaxonomyAxis.scale => scale,
      TaxonomyAxis.origin => origin,
      TaxonomyAxis.narrative => narrative,
    };
  }

  /// [facet] 为空时，这一轴上的游戏都算匹配。
  bool matches(TaxonomyAxis axis, Object? facet) {
    return facet == null || this.facet(axis) == facet;
  }
}

/// 目录顶部可以切换的轴。
///
/// [scale]、[origin]、[narrative] 同属规模与开发主体，
/// 分成三轴是为了能单独点选。
enum TaxonomyAxis { play, setting, age, presentation, scale, origin, narrative }

/// 玩法机制。按核心操作划分，也是格子上的分类归属。
enum PlayMechanic {
  /// 走位、闪避、时机。
  action,

  /// 角色成长。
  rpg,

  /// 经营、排布、决策。
  strategy,

  /// 远程攻击。
  shooter,

  /// 模仿一套现实系统。
  simulation,

  /// 规则下的推导。
  puzzle,

  /// 自由搭建。
  sandbox,

  /// 近身对打。
  fighting,

  /// 按一项运动的规则来回。
  sports,
}

/// 题材与设定。和玩法是两条独立的坐标。
enum GameSetting {
  /// 光隙、法术、非现实生物。
  fantasy,

  /// 未来、太空、技术。
  scienceFiction,

  /// 历史或军事。
  historical,

  /// 当代城市里的现实生活。
  urban,

  /// 武侠或仙侠。
  wuxia,

  /// 惊吓和不安。
  horror,

  /// 二次元。
  anime,

  /// 没有世界观，只有规则和形状。
  abstract,
}

/// 适龄。用于内容适宜性，不描述玩法难度。
enum AgeRating {
  /// 全年龄。
  everyone,

  /// 12+。
  plus12,

  /// 16+。
  plus16,

  /// 18+。
  plus18,
}

/// 画面怎么呈现。
enum GamePresentation {
  /// 平面 2D。
  twoD,

  /// 像素。
  pixel,

  /// 3D。
  threeD,

  /// VR 或 AR。
  immersive,

  /// 文字交互。
  text,
}

/// 美术风格。描述笔触，不换一条技术轴。
enum GameArt {
  /// 色块。
  flat,

  /// 线稿。
  line,
}

/// 体量与开发规模。
enum GameScale {
  /// 3A。
  blockbuster,

  /// 独立游戏。
  indie,

  /// 休闲小游戏。
  casual,
}

/// 开发地区。
enum GameOrigin {
  /// 国产。
  domestic,

  /// 日系。
  japanese,

  /// 欧美。
  western,
}

/// 叙事结构。没有剧情主线、一局打到底的归入 [endless]。
enum GameNarrative {
  /// 线性。
  linear,

  /// 开放世界。
  openWorld,

  /// 反复死亡后重开一局、进程靠局外积累。
  roguelike,

  /// 无尽。一局内打分，没有章节。
  endless,
}

extension TaxonomyAxisFacets on TaxonomyAxis {
  /// 这一轴上的全部分类，按声明顺序。
  List<Object> get options => switch (this) {
    TaxonomyAxis.play => PlayMechanic.values,
    TaxonomyAxis.setting => GameSetting.values,
    TaxonomyAxis.age => AgeRating.values,
    TaxonomyAxis.presentation => GamePresentation.values,
    TaxonomyAxis.scale => GameScale.values,
    TaxonomyAxis.origin => GameOrigin.values,
    TaxonomyAxis.narrative => GameNarrative.values,
  };

  /// 目录里已经有游戏的分类排在前面，空分类留在后面。
  List<Object> ordered(Iterable<GameClassification> items) {
    final used = <Object>{for (final item in items) item.facet(this)};
    final active = <Object>[];
    final idle = <Object>[];
    for (final option in options) {
      if (used.contains(option)) {
        active.add(option);
      } else {
        idle.add(option);
      }
    }
    return [...active, ...idle];
  }

  /// 目录里是否已有游戏落在 [facet] 上。
  bool hasGames(Object facet, Iterable<GameClassification> items) {
    for (final item in items) {
      if (item.facet(this) == facet) {
        return true;
      }
    }
    return false;
  }
}
