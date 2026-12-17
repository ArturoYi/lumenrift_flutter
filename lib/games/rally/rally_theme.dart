import 'package:material_ui/material_ui.dart';

/// 「对拉」的一套颜色和文字。
///
/// 只有陶土这一个色相：场地、车、球和记分只差明暗。
/// 不跟随应用的浅色或深色。
abstract final class RallyTheme {
  /// 画布。陶土压到近黑。
  static const canvas = Color(0xFF1A100C);

  /// 标题和结算遮罩。
  static const veil = Color(0xE61A100C);

  /// 场地面。
  static const court = Color(0xFF8C4E32);

  /// 场地内沿，比场地面更深。
  static const courtInner = Color(0xFF6E3C26);

  /// 边线和网。
  static const line = Color(0xFFF0D0C0);

  /// 球。
  static const ball = Color(0xFFF6EBE4);

  /// 甜区闪光。
  static const flash = Color(0xFFE8A090);

  /// 落点圈。
  static const marker = Color(0xFFE8A090);

  /// 车身。
  static const shell = Color(0xFFF3E0D4);

  /// 车顶。
  static const dome = Color(0xFFC4623A);

  /// 记分牌。
  static const board = Color(0xFF3A241C);

  /// 标题和正文。
  static const text = Color(0xFFF6EBE4);

  /// 次要说明。
  static const caption = Color(0xFFC4A090);

  /// 铺在陶土底上的字。
  static const onDome = Color(0xFF1A100C);

  /// 没选中的深度键。
  static const chip = Color(0xFF5C3424);

  /// 开局标题。
  static const display = TextStyle(
    color: text,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1.1,
  );

  /// 结算标题。
  static const headline = TextStyle(
    color: text,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.1,
  );

  /// 记分牌上的比分。
  static const score = TextStyle(
    color: text,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.15,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 记分牌上的小字。
  static const boardHint = TextStyle(
    color: caption,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.3,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 结算时的回合数。
  static const result = TextStyle(
    color: line,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 舞台说明。
  static const body = TextStyle(color: caption, fontSize: 16, height: 1.4);

  /// 更短的舞台说明。
  static const hint = TextStyle(color: caption, fontSize: 13, height: 1.4);

  /// 深度键上的字。
  static const chipText = TextStyle(
    color: text,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1,
  );

  /// 主按钮。最小高度 48，圆角 8。
  static final button = FilledButton.styleFrom(
    backgroundColor: dome,
    foregroundColor: onDome,
    minimumSize: const Size(160, 48),
    padding: const EdgeInsets.symmetric(horizontal: 24),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );
}
