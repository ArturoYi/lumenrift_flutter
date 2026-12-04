import 'package:material_ui/material_ui.dart';

/// 「光隙」的一套颜色和文字。
///
/// 只有这一套，不跟随应用的浅色或深色。其它游戏各自定义，不读这里。
abstract final class RiftTheme {
  /// 画布。
  static const canvas = Color(0xFF100E0C);

  /// 标题和结算遮罩。
  static const veil = Color(0xE6100E0C);

  /// 光核，以及亮起的生命点。
  static const core = Color(0xFFE6B15A);

  /// 流萤，以及受伤闪烁时的光核。
  static const coreSoft = Color(0xFFF3D7A1);

  /// 裂隙描边。
  static const stroke = Color(0xFF8A5A22);

  /// 裂隙中心。描边色降低透明度。
  static final riftFill = stroke.withValues(alpha: 0.45);

  /// 光核和流萤的光晕。
  static const glow = Color(0x66E6B15A);

  /// 背景裂隙线。
  static const rift = Color(0x33E6B15A);

  /// 标题和正文。
  static const text = Color(0xFFF3E6C8);

  /// 次要说明。
  static const caption = Color(0xFFB7A892);

  /// 铺在琥珀底上的字。
  static const onCore = Color(0xFF1A140C);

  /// 已经失去的光核。
  static final lifeOff = core.withValues(alpha: 0.24);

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

  /// 局内分数。
  static const score = TextStyle(
    color: text,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1,
  );

  /// 结算分数。
  static const result = TextStyle(
    color: core,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1,
  );

  /// 舞台说明。
  static const body = TextStyle(color: caption, fontSize: 16, height: 1.4);

  /// 更短的舞台说明。
  static const hint = TextStyle(color: caption, fontSize: 13, height: 1.4);

  /// 主按钮。最小高度 48，便于触控。
  static final button = FilledButton.styleFrom(
    backgroundColor: core,
    foregroundColor: onCore,
    minimumSize: const Size(160, 48),
    padding: const EdgeInsets.symmetric(horizontal: 24),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );
}
