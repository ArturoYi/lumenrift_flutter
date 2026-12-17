import 'package:material_ui/material_ui.dart';

/// 「2048」自己的颜色和文字。
///
/// 棋盘和方块用设计稿里的那套暖色，不跟随应用的浅色或深色。
/// 按钮用和棋盘同一家族的深褐，避免再引入一个色相。
abstract final class Twenty48Theme {
  /// 页面底色。
  static const page = Color(0xFFFAF8EF);

  /// 标题、低分方块上的字，以及返回键。
  static const ink = Color(0xFF776E65);

  /// 棋盘底。
  static const board = Color(0xFFBBADA0);

  /// 空格子。
  static const empty = Color(0xFFCDC1B4);

  /// 8 及以上方块上的字，也铺在深色按钮上。
  static const bright = Color(0xFFF9F6F2);

  /// 底栏和方向键。
  static const button = Color(0xFF8F7A66);

  /// 胜利和结算后面的一层。仍能看见棋盘。
  static const veil = Color(0xCCEEE4DA);

  /// 次要说明。
  static const caption = Color(0xFF8A8078);

  /// 页标题。
  static const title = TextStyle(
    color: ink,
    fontSize: 40,
    fontWeight: FontWeight.w800,
    height: 1,
  );

  /// 分数盒里的数字。
  static const score = TextStyle(
    color: bright,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 分数盒上的小标题。
  static const scoreLabel = TextStyle(
    color: bright,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: 0.4,
  );

  /// 加分飘字。
  static const gain = TextStyle(
    color: ink,
    fontSize: 18,
    fontWeight: FontWeight.w800,
    height: 1,
  );

  /// 遮罩上的标题。
  static const headline = TextStyle(
    color: ink,
    fontSize: 36,
    fontWeight: FontWeight.w800,
    height: 1.1,
  );

  /// 遮罩正文。
  static const body = TextStyle(color: ink, fontSize: 16, height: 1.4);

  /// 结算里的一行数字。
  static const stat = TextStyle(
    color: ink,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 主按钮。高度 48，圆角 6。
  static final filled = FilledButton.styleFrom(
    backgroundColor: button,
    foregroundColor: bright,
    disabledBackgroundColor: Color(0x668F7A66),
    disabledForegroundColor: Color(0xB3F9F6F2),
    minimumSize: const Size(48, 48),
    padding: const EdgeInsets.symmetric(horizontal: 12),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
    textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
  );

  /// 方向键。固定 48。
  static final arrow = IconButton.styleFrom(
    backgroundColor: button,
    foregroundColor: bright,
    minimumSize: const Size(48, 48),
    fixedSize: const Size(48, 48),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
    ),
  );

  /// [value] 的底色和字色。2048 以上都用深褐。
  static TileTone tone(int value) {
    return switch (value) {
      2 => const TileTone(Color(0xFFEEE4DA), ink),
      4 => const TileTone(Color(0xFFEDE0C8), ink),
      8 => const TileTone(Color(0xFFF2B179), bright),
      16 => const TileTone(Color(0xFFF59563), bright),
      32 => const TileTone(Color(0xFFF67C5F), bright),
      64 => const TileTone(Color(0xFFF65E3B), bright),
      128 => const TileTone(Color(0xFFEDCF72), bright),
      256 => const TileTone(Color(0xFFEDCC61), bright),
      512 => const TileTone(Color(0xFFEDC850), bright),
      1024 => const TileTone(Color(0xFFEDC53F), bright),
      2048 => const TileTone(Color(0xFFEDC22E), bright),
      _ => const TileTone(Color(0xFF3C3A32), bright),
    };
  }

  /// 按位数缩字号。基准格宽 106.25，对应 500 的棋盘。
  static double fontSize(int value, double cell) {
    final digits = '$value'.length;
    final base = switch (digits) {
      <= 2 => 48.0,
      3 => 40.0,
      4 => 32.0,
      _ => 26.0,
    };
    return base * cell / 106.25;
  }
}

/// 一块方块的底色和字色。
class TileTone {
  /// [background] 铺满格子，[foreground] 写数字。
  const TileTone(this.background, this.foreground);

  /// 方块底色。
  final Color background;

  /// 数字颜色。
  final Color foreground;
}

/// 动效时长。减弱动态效果时调用方把它们当成 0。
abstract final class Twenty48Motion {
  /// 位移。
  static const move = Duration(milliseconds: 100);

  /// 合成弹跳。
  static const pop = Duration(milliseconds: 120);

  /// 新方块出现。
  static const appear = Duration(milliseconds: 80);

  /// 一步动画的总长，等于位移、弹跳和出现相加。
  static const turn = Duration(milliseconds: 300);

  /// 无效移动的抖动。
  static const shake = Duration(milliseconds: 80);

  /// 结算层淡入。
  static const veil = Duration(milliseconds: 200);

  /// 加分向上淡出。
  static const gain = Duration(milliseconds: 400);

  /// 位移在整段进度里结束的位置。
  static const moveEnd = 100 / 300;

  /// 弹跳在整段进度里结束的位置。
  static const popEnd = 220 / 300;
}
