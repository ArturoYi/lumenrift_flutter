import 'dart:ui';

/// 应用壳层的颜色。浅色和深色两套表面都从这里取。
///
/// 只给目录、设置和加载、缺失这些壳层页面用。
/// 游戏不读这个文件。每款游戏在自己的目录里定义一套颜色，
/// 不跟随这里的明暗切换。
abstract final class LumenPalette {
  /// 深色页底。
  static const ink = Color(0xFF100E0C);

  /// 主色。深色按钮和深色滑条用它。
  static const amber = Color(0xFFE6B15A);

  /// 深琥珀。浅色里压在纸色上仍能辨认的主色。
  static const amberDeep = Color(0xFF8A5A22);

  /// 深色标题和正文。
  static const parchment = Color(0xFFF3E6C8);

  /// 深色次要说明。
  static const mist = Color(0xFFB7A892);

  /// 浅色标题和正文，也是铺在琥珀底上的深色字。
  static const inkText = Color(0xFF1A140C);

  /// 浅色页底。
  static const paper = Color(0xFFF6F1E6);

  /// 浅色卡片底。
  static const paperCard = Color(0xFFFFFBF4);

  /// 浅色卡片边线。
  static const paperLine = Color(0xFFB18743);

  /// 浅色次要说明。
  static const inkMist = Color(0xFF5C5146);

  /// 浅色滑条未激活轨道，以及浅色开关的未选轨道。
  static const amberWash = Color(0xFFD9B57B);

  /// 滑条按下时的涟漪，低透明度琥珀。
  static const amberLine = Color(0x33E6B15A);
}
