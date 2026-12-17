import 'package:lumenrift_flutter/l10n/app_localizations.dart';

import '../games/game_taxonomy.dart';

/// 筛选轴的名称。
String axisLabel(AppLocalizations l10n, TaxonomyAxis axis) {
  return switch (axis) {
    TaxonomyAxis.play => l10n.catalogAxisPlay,
    TaxonomyAxis.setting => l10n.catalogAxisSetting,
    TaxonomyAxis.age => l10n.catalogAxisAge,
    TaxonomyAxis.presentation => l10n.catalogAxisPresentation,
    TaxonomyAxis.scale => l10n.catalogAxisScale,
    TaxonomyAxis.origin => l10n.catalogAxisOrigin,
    TaxonomyAxis.narrative => l10n.catalogAxisNarrative,
  };
}

/// 一个分类取值的名称。
String facetLabel(AppLocalizations l10n, Object facet) {
  return switch (facet) {
    final PlayMechanic value => _play(l10n, value),
    final GameSetting value => _setting(l10n, value),
    final AgeRating value => _age(l10n, value),
    final GamePresentation value => _presentation(l10n, value),
    final GameArt value => _art(l10n, value),
    final GameScale value => _scale(l10n, value),
    final GameOrigin value => _origin(l10n, value),
    final GameNarrative value => _narrative(l10n, value),
    _ => throw ArgumentError.value(facet, 'facet', 'Unknown catalog facet'),
  };
}

/// 格子底部那一行。
///
/// 呈现轴把技术名称和美术风格写在一起，其它轴只写该轴上的分类。
String tileCaption(
  AppLocalizations l10n,
  TaxonomyAxis axis,
  GameClassification classification,
) {
  if (axis == TaxonomyAxis.presentation) {
    return '${facetLabel(l10n, classification.presentation)} · ${facetLabel(l10n, classification.art)}';
  }
  return facetLabel(l10n, classification.facet(axis));
}

String _play(AppLocalizations l10n, PlayMechanic value) {
  return switch (value) {
    PlayMechanic.action => l10n.playAction,
    PlayMechanic.rpg => l10n.playRpg,
    PlayMechanic.strategy => l10n.playStrategy,
    PlayMechanic.shooter => l10n.playShooter,
    PlayMechanic.simulation => l10n.playSimulation,
    PlayMechanic.puzzle => l10n.playPuzzle,
    PlayMechanic.sandbox => l10n.playSandbox,
    PlayMechanic.fighting => l10n.playFighting,
    PlayMechanic.sports => l10n.playSports,
  };
}

String _setting(AppLocalizations l10n, GameSetting value) {
  return switch (value) {
    GameSetting.fantasy => l10n.settingFantasy,
    GameSetting.scienceFiction => l10n.settingScience,
    GameSetting.historical => l10n.settingHistorical,
    GameSetting.urban => l10n.settingUrban,
    GameSetting.wuxia => l10n.settingWuxia,
    GameSetting.horror => l10n.settingHorror,
    GameSetting.anime => l10n.settingAnime,
    GameSetting.abstract => l10n.settingAbstract,
  };
}

String _age(AppLocalizations l10n, AgeRating value) {
  return switch (value) {
    AgeRating.everyone => l10n.ageEveryone,
    AgeRating.plus12 => l10n.age12,
    AgeRating.plus16 => l10n.age16,
    AgeRating.plus18 => l10n.age18,
  };
}

String _presentation(AppLocalizations l10n, GamePresentation value) {
  return switch (value) {
    GamePresentation.twoD => l10n.present2d,
    GamePresentation.pixel => l10n.presentPixel,
    GamePresentation.threeD => l10n.present3d,
    GamePresentation.immersive => l10n.presentVr,
    GamePresentation.text => l10n.presentText,
  };
}

String _art(AppLocalizations l10n, GameArt value) {
  return switch (value) {
    GameArt.flat => l10n.artFlat,
    GameArt.line => l10n.artLine,
  };
}

String _scale(AppLocalizations l10n, GameScale value) {
  return switch (value) {
    GameScale.blockbuster => l10n.scaleAaa,
    GameScale.indie => l10n.scaleIndie,
    GameScale.casual => l10n.scaleCasual,
  };
}

String _origin(AppLocalizations l10n, GameOrigin value) {
  return switch (value) {
    GameOrigin.domestic => l10n.originDomestic,
    GameOrigin.japanese => l10n.originJapanese,
    GameOrigin.western => l10n.originWestern,
  };
}

String _narrative(AppLocalizations l10n, GameNarrative value) {
  return switch (value) {
    GameNarrative.linear => l10n.narrativeLinear,
    GameNarrative.openWorld => l10n.narrativeOpen,
    GameNarrative.roguelike => l10n.narrativeRogue,
    GameNarrative.endless => l10n.narrativeEndless,
  };
}
