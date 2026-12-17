import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../games/game_module.dart';
import '../../games/game_taxonomy.dart';
import '../app_providers.dart';

/// 目录页的筛选状态。离开路由后释放。
final catalogViewModelProvider =
    NotifierProvider.autoDispose<CatalogViewModel, CatalogModel>(
      CatalogViewModel.new,
    );

/// 目录页当前选中的分类。
class CatalogModel {
  /// [axis] 是分类轴，[facet] 为空表示这一轴上的全部游戏。
  const CatalogModel({this.axis = TaxonomyAxis.play, this.facet});

  /// 当前分类轴。
  final TaxonomyAxis axis;

  /// 当前轴上选中的一项。为空表示全部。
  final Object? facet;

  /// 换轴时清空筛选项。
  CatalogModel selectAxis(TaxonomyAxis axis) {
    return CatalogModel(axis: axis);
  }

  /// 在当前轴上改筛选项。
  CatalogModel selectFacet(Object? facet) {
    return CatalogModel(axis: axis, facet: facet);
  }
}

/// 目录页的 ViewModel。
///
/// 游戏列表来自 [appDependenciesProvider]。筛选只读分类，不改这份列表。
/// 页面还在树上时保留当前轴和筛选项，离开路由后释放。
class CatalogViewModel extends Notifier<CatalogModel> {
  @override
  CatalogModel build() => const CatalogModel();

  /// 已注册的游戏。顺序就是格子的顺序。
  List<GameModule> get modules =>
      ref.read(appDependenciesProvider).catalog.modules;

  /// 每个游戏的分类，顺序与 [modules] 一致。
  List<GameClassification> get classifications => [
    for (final module in modules) module.classification,
  ];

  /// 符合当前轴和筛选项的游戏。筛选项为空时是全部。
  List<GameModule> get visible {
    final selection = state;
    return [
      for (final module in modules)
        if (module.classification.matches(selection.axis, selection.facet))
          module,
    ];
  }

  /// 切换分类轴，并清空这一轴上的筛选项。
  void selectAxis(TaxonomyAxis axis) {
    state = state.selectAxis(axis);
  }

  /// 在当前轴上选择一项。传入 `null` 表示全部。
  void selectFacet(Object? facet) {
    state = state.selectFacet(facet);
  }
}
