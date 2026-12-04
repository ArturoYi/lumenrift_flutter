import 'package:material_ui/material_ui.dart';

import '../theme/lumen_palette.dart';

/// 按 [brightness] 构建浅色或深色主题。
///
/// 两套都从 [LumenPalette.amber] 这一色相取色。深色用墨底和羊皮纸字，
/// 浅色用纸色底和墨色字。浅色的主色改用深琥珀，压在纸色上仍能辨认。
/// 游戏画布不读这套主题，仍铺在 [LumenPalette.ink] 上。
ThemeData buildLumenTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final surface = dark ? LumenPalette.ink : LumenPalette.paper;
  final onSurface = dark ? LumenPalette.parchment : LumenPalette.inkText;
  final caption = dark ? LumenPalette.mist : LumenPalette.inkMist;
  final primary = dark ? LumenPalette.amber : LumenPalette.amberDeep;
  final onPrimary = dark ? LumenPalette.inkText : LumenPalette.paper;
  // 深色控件轨道沿用种子色。浅色改成纸色上仍可辨认的琥珀。
  final seeded = ColorScheme.fromSeed(
    seedColor: LumenPalette.amber,
    brightness: brightness,
  );
  final scheme = seeded.copyWith(
    primary: primary,
    onPrimary: onPrimary,
    secondary: primary,
    onSecondary: onPrimary,
    tertiary: primary,
    onTertiary: onPrimary,
    surface: surface,
    onSurface: onSurface,
    onSurfaceVariant: caption,
    outline: dark ? null : LumenPalette.amberDeep,
    surfaceContainerHighest: dark ? null : LumenPalette.amberWash,
    primaryContainer: dark ? null : LumenPalette.amber,
    onPrimaryContainer: dark ? null : LumenPalette.inkText,
  );
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: surface,
    colorScheme: scheme,
    extensions: [
      LumenColors(
        card: dark
            ? LumenPalette.amber.withValues(alpha: 0.08)
            : LumenPalette.paperCard,
        cardBorder: dark ? const Color(0x00000000) : LumenPalette.paperLine,
      ),
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      foregroundColor: onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: primary,
      thumbColor: primary,
      inactiveTrackColor: dark
          ? LumenPalette.amberDeep
          : LumenPalette.amberWash,
      overlayColor: const Color(0x33E6B15A),
    ),
    listTileTheme: ListTileThemeData(iconColor: primary, textColor: onSurface),
  );
}

/// 壳层在两套主题里不一样的表面色。
///
/// 文字用 [ColorScheme.onSurface] 和 [ColorScheme.onSurfaceVariant]。
/// 游戏画布仍用 [LumenPalette]，不读这里。
@immutable
class LumenColors extends ThemeExtension<LumenColors> {
  /// 卡片底色 [card]，边线 [cardBorder]。边线全透明时不占宽度。
  const LumenColors({required this.card, required this.cardBorder});

  /// 目录卡片的底色。
  final Color card;

  /// 目录卡片的边线。深色为全透明。
  final Color cardBorder;

  /// 读取当前主题上的壳层表面色。
  ///
  /// 主题没有挂上 [LumenColors] 时，调试模式断言失败。
  static LumenColors of(BuildContext context) {
    final colors = Theme.of(context).extension<LumenColors>();
    assert(colors != null, 'LumenColors is missing from the theme');
    return colors!;
  }

  @override
  LumenColors copyWith({Color? card, Color? cardBorder}) {
    return LumenColors(
      card: card ?? this.card,
      cardBorder: cardBorder ?? this.cardBorder,
    );
  }

  @override
  LumenColors lerp(ThemeExtension<LumenColors>? other, double t) {
    if (other is! LumenColors) {
      return this;
    }
    return LumenColors(
      card: Color.lerp(card, other.card, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
    );
  }
}
