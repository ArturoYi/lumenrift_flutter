import 'dart:ui';

/// 应用壳层的颜色。浅色和深色两套表面都从这里取。
///
/// 只给目录、设置和加载、缺失这些壳层页面用。
/// 游戏不读这个文件。每款游戏在自己的目录里定义一套颜色，
/// 不跟随这里的明暗切换。
abstract final class LumenPalette {
  /// 深色页底。
  static const ink = Color(0xFF070B16);

  /// 品牌紫。浅色强调容器，以及标志的左侧面。
  static const violet = Color(0xFF8973FE);

  /// 浅色主色。同一紫相压暗，白字压在上面仍能辨认。
  static const violetDeep = Color(0xFF7458F0);

  /// 品牌天蓝。深色主色，以及标志的右侧受光面。
  static const sky = Color(0xFF84BAFE);

  /// 深色标题和正文。
  static const frost = Color(0xFFF4F7FF);

  /// 深色次要说明。
  static const mist = Color(0xFF9AA8C7);

  /// 浅色标题和正文，也是铺在天蓝底上的深色字。
  static const inkText = Color(0xFF1A1C2E);

  /// 浅色页底。
  static const paper = Color(0xFFF5F7FB);

  /// 浅色卡片底。
  static const paperCard = Color(0xFFFFFFFF);

  /// 浅色卡片边线。
  static const paperLine = Color(0xFFD5DDF0);

  /// 浅色次要说明。
  static const inkMist = Color(0xFF5E667A);

  /// 浅色滑条未激活轨道，以及浅色开关的未选轨道。
  static const wash = Color(0xFFE4E7F4);

  /// 深色滑条未激活轨道。
  static const nightTrack = Color(0xFF243044);

  /// 滑条按下时的涟漪，低透明度紫。
  static const violetLine = Color(0x338973FE);
}
