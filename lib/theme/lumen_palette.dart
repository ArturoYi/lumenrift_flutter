import 'dart:ui';

/// 同一琥珀色相。深色铺在墨底上，浅色铺在纸色上。
///
/// 层次只靠明度和透明度区分，不另加色相。
abstract final class LumenPalette {
  /// 深色页底。
  static const ink = Color(0xFF100E0C);

  /// 标题和结算遮罩，约 90% 不透明的墨色。
  static const inkVeil = Color(0xE6100E0C);

  /// 主色：光核、深色按钮和深色滑条。
  static const amber = Color(0xFFE6B15A);

  /// 深琥珀：裂隙描边、圆盘描边、深色滑条未激活轨道，以及浅色里的主色。
  static const amberDeep = Color(0xFF8A5A22);

  /// 浅琥珀：流萤，以及受伤闪烁时的光核。
  static const amberSoft = Color(0xFFF3D7A1);

  /// 深色标题和正文。
  static const parchment = Color(0xFFF3E6C8);

  /// 深色次要说明文字。
  static const mist = Color(0xFFB7A892);

  /// 铺在琥珀底上的深色文字，也是浅色标题和正文。
  static const inkText = Color(0xFF1A140C);

  /// 背景裂隙线，低透明度琥珀。
  static const riftLine = Color(0x33E6B15A);

  /// 光核和流萤的光晕。
  static const halo = Color(0x66E6B15A);

  /// 浅色页底。
  static const paper = Color(0xFFF6F1E6);

  /// 浅色卡片底。
  static const paperCard = Color(0xFFFFFBF4);

  /// 浅色卡片边线。
  static const paperLine = Color(0xFFB18743);

  /// 浅色次要说明文字。
  static const inkMist = Color(0xFF5C5146);

  /// 浅色滑条未激活轨道，以及浅色开关的未选轨道。
  static const amberWash = Color(0xFFD9B57B);
}
