import 'package:material_ui/material_ui.dart';

import 'lumen_palette.dart';

/// 应用壳层的一套表面。浅色和深色各一份。
///
/// 应用主题只读这里。游戏不跟随这两套表面，各自定义一套颜色。
/// 可空角色留空时，主题沿用由 [seed] 生成的颜色。
@immutable
class LumenShell {
  const LumenShell({
    required this.surface,
    required this.onSurface,
    required this.caption,
    required this.primary,
    required this.onPrimary,
    required this.card,
    required this.cardBorder,
    required this.track,
    this.outline,
    this.highest,
    this.primaryContainer,
    this.onPrimaryContainer,
  });

  /// 种子色。两套壳层都从这一紫生成未单独指定的角色。
  static const seed = LumenPalette.violet;

  /// 滑条按下时的涟漪。
  static const sliderOverlay = LumenPalette.violetLine;

  /// 纸色壳层。主色用深紫，压在纸色上仍能辨认。
  static const light = LumenShell(
    surface: LumenPalette.paper,
    onSurface: LumenPalette.inkText,
    caption: LumenPalette.inkMist,
    primary: LumenPalette.violetDeep,
    onPrimary: LumenPalette.paper,
    card: LumenPalette.paperCard,
    cardBorder: LumenPalette.paperLine,
    track: LumenPalette.wash,
    outline: LumenPalette.violetDeep,
    highest: LumenPalette.wash,
    primaryContainer: LumenPalette.violet,
    onPrimaryContainer: LumenPalette.inkText,
  );

  /// 夜色壳层。主色用天蓝，卡片只铺一层很淡的紫，边线不占宽度。
  static final dark = LumenShell(
    surface: LumenPalette.ink,
    onSurface: LumenPalette.frost,
    caption: LumenPalette.mist,
    primary: LumenPalette.sky,
    onPrimary: LumenPalette.ink,
    card: LumenPalette.violet.withValues(alpha: 0.10),
    cardBorder: const Color(0x00000000),
    track: LumenPalette.nightTrack,
  );

  /// 按明暗取壳层。深色用 [dark]，其余用 [light]。
  static LumenShell of(Brightness brightness) {
    return brightness == Brightness.dark ? dark : light;
  }

  /// 页底。
  final Color surface;

  /// 标题和正文。
  final Color onSurface;

  /// 次要说明。
  final Color caption;

  /// 主按钮、图标和滑条激活段。
  final Color primary;

  /// 铺在 [primary] 上的字。
  final Color onPrimary;

  /// 目录卡片的底色。
  final Color card;

  /// 目录卡片的边线。全透明时不占宽度。
  final Color cardBorder;

  /// 滑条未激活轨道。
  final Color track;

  /// 浅色控件描边。深色留空。
  final Color? outline;

  /// 浅色开关的未选轨道。深色留空。
  final Color? highest;

  /// 浅色里比主色更亮的紫容器。深色留空。
  final Color? primaryContainer;

  /// 铺在 [primaryContainer] 上的字。深色留空。
  final Color? onPrimaryContainer;
}
