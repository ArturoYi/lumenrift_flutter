import 'package:material_ui/material_ui.dart';

import '../theme/lumen_shell.dart';

/// 按 [brightness] 构建应用壳层的浅色或深色主题。
///
/// 表面色来自 [LumenShell]，字级由 [LumenText] 按这套表面色生成。
/// 两套都从紫和天蓝来。深色用夜色底和冷白字，浅色用纸色底和墨色字。
/// 浅色的主色改用深紫，压在纸色上仍能辨认。深色主色用天蓝。
/// 游戏不读这份主题，各自定义一套颜色。
ThemeData buildLumenTheme(Brightness brightness) {
  final shell = LumenShell.of(brightness);
  final seeded = ColorScheme.fromSeed(
    seedColor: LumenShell.seed,
    brightness: brightness,
  );
  final scheme = seeded.copyWith(
    primary: shell.primary,
    onPrimary: shell.onPrimary,
    secondary: shell.primary,
    onSecondary: shell.onPrimary,
    tertiary: shell.primary,
    onTertiary: shell.onPrimary,
    surface: shell.surface,
    onSurface: shell.onSurface,
    onSurfaceVariant: shell.caption,
    outline: shell.outline,
    surfaceContainerHighest: shell.highest,
    primaryContainer: shell.primaryContainer,
    onPrimaryContainer: shell.onPrimaryContainer,
  );
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: shell.surface,
    colorScheme: scheme,
    extensions: [
      LumenColors(card: shell.card, cardBorder: shell.cardBorder),
      LumenText.fromShell(shell),
    ],
    appBarTheme: AppBarTheme(
      backgroundColor: shell.surface,
      foregroundColor: shell.onSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: shell.primary,
      thumbColor: shell.primary,
      inactiveTrackColor: shell.track,
      overlayColor: LumenShell.sliderOverlay,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: shell.primary,
      textColor: shell.onSurface,
    ),
  );
}

/// 壳层在两套主题里不一样的表面色。
///
/// 文字用 [LumenText]。[ColorScheme.onSurface] 仍是同一套字色，供组件默认使用。
/// 游戏不读这里。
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

/// 壳层字级。浅色和深色只换颜色，字号和字重相同。
///
/// 游戏文字由各游戏自己定义，不读这里。
@immutable
class LumenText extends ThemeExtension<LumenText> {
  /// 大标题 [display]，标题 [title]，分组标题 [section]。
  /// 说明 [body]，更短的说明 [detail]。
  const LumenText({
    required this.display,
    required this.title,
    required this.section,
    required this.body,
    required this.detail,
  });

  /// 用 [shell] 的字色生成一套字级。
  factory LumenText.fromShell(LumenShell shell) {
    return LumenText(
      display: TextStyle(
        color: shell.onSurface,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      title: TextStyle(
        color: shell.onSurface,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      section: TextStyle(
        color: shell.onSurface,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      body: TextStyle(color: shell.caption, fontSize: 16, height: 1.4),
      detail: TextStyle(color: shell.caption, fontSize: 14, height: 1.4),
    );
  }

  /// 大标题。目录为空时使用。
  final TextStyle display;

  /// 卡片标题，以及加载、缺失说明。
  final TextStyle title;

  /// 设置页的分组标题。
  final TextStyle section;

  /// 次要说明。
  final TextStyle body;

  /// 更短的次要说明。卡片摘要和音量标签使用。
  final TextStyle detail;

  /// 读取当前主题上的壳层字级。
  ///
  /// 主题没有挂上 [LumenText] 时，调试模式断言失败。
  static LumenText of(BuildContext context) {
    final text = Theme.of(context).extension<LumenText>();
    assert(text != null, 'LumenText is missing from the theme');
    return text!;
  }

  @override
  LumenText copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? section,
    TextStyle? body,
    TextStyle? detail,
  }) {
    return LumenText(
      display: display ?? this.display,
      title: title ?? this.title,
      section: section ?? this.section,
      body: body ?? this.body,
      detail: detail ?? this.detail,
    );
  }

  @override
  LumenText lerp(ThemeExtension<LumenText>? other, double t) {
    if (other is! LumenText) {
      return this;
    }
    return LumenText(
      display: TextStyle.lerp(display, other.display, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
      section: TextStyle.lerp(section, other.section, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      detail: TextStyle.lerp(detail, other.detail, t)!,
    );
  }
}
