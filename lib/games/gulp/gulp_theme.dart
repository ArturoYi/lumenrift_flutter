import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// 「吞咽之城」的颜色和文字。
///
/// 草地、马路、出租车和洞口各用各的颜色，读起来像一座玩具城。
/// 标题遮罩是浅的，返回键和标题用深色。局内徽章是深色底、白字。
/// 不跟随应用的浅色或深色。
abstract final class GulpTheme {
  /// 舞台底，也是草地。
  static const grass = Color(0xFF7EBE62);

  /// 草地的暗块，用来打破一整片平涂。
  static const grassDeep = Color(0xFF69A84E);

  /// 舞台底色。
  static const canvas = grass;

  /// 马路。
  static const road = Color(0xFF8E98A8);

  /// 人行道。
  static const sidewalk = Color(0xFFD7DDE6);

  /// 车道线和斑马线。
  static const lane = Color(0xFFF7F8FB);

  /// 洞口外一圈裂开的路面。
  static const asphalt = Color(0xFF5C616B);

  /// 洞口。
  static const hole = Color(0xFF16120F);

  /// 洞心，比洞口更暗。
  static const holeCore = Color(0xFF050403);

  /// 裂痕。
  static const crack = Color(0xFF3A342E);

  /// 出租车车身。
  static const taxi = Color(0xFFF0C31A);

  /// 出租车顶灯和车顶。
  static const taxiDark = Color(0xFFC8960A);

  /// 轿车的三种车身。
  static const carPink = Color(0xFFF08AAD);

  /// 轿车的三种车身。
  static const carBlue = Color(0xFF6EB6F2);

  /// 轿车的三种车身。
  static const carMint = Color(0xFF7ED0C4);

  /// 货车。
  static const truckBody = Color(0xFF6E92D4);

  /// 房屋墙面。
  static const houseWall = Color(0xFFF6E7C8);

  /// 房屋屋顶。
  static const houseRoof = Color(0xFFE08A3A);

  /// 摩天大楼的玻璃墙。
  static const towerWall = Color(0xFF8EC6F4);

  /// 窗。
  static const window = Color(0xFFEFF6FF);

  /// 树冠。
  static const tree = Color(0xFF4EAE58);

  /// 树冠的暗面。
  static const treeDeep = Color(0xFF3C8E46);

  /// 路锥。
  static const cone = Color(0xFFE36A32);

  /// 深色字，也是返回键和车轮。
  static const ink = Color(0xFF241C14);

  /// 标题和结算遮罩。浅色，深色字还看得清。
  static const veil = Color(0xF2F4F1E8);

  /// 标题和正文。
  static const text = ink;

  /// 次要说明。
  static const caption = Color(0xFF5C5348);

  /// 主按钮。
  static const accent = Color(0xFFE07A32);

  /// 铺在主按钮上的字。
  static const onAccent = Color(0xFFFFFFFF);

  /// 局内徽章底。
  static const hud = Color(0xFF2C2448);

  /// 局内徽章上的字。
  static const hudText = Color(0xFFFFFFFF);

  /// 吞下后飘起的加分。
  static const popup = Color(0xFFFFD84A);

  /// 物件落下的影子。
  static const shadow = Color(0x55302818);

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

  /// 盖在洞口上方的短句。白字加深色描边，草地上看得出。
  static const shout = TextStyle(
    color: hudText,
    fontSize: 28,
    fontWeight: FontWeight.w900,
    height: 1.15,
    shadows: [
      Shadow(color: hud, offset: Offset(2, 2)),
      Shadow(color: hud, offset: Offset(-2, 2)),
      Shadow(color: hud, offset: Offset(2, -2)),
      Shadow(color: hud, offset: Offset(-2, -2)),
    ],
  );

  /// 局内徽章里的字。等宽数字，倒计时跳动时不左右跳。
  static const pill = TextStyle(
    color: hudText,
    fontSize: 16,
    fontWeight: FontWeight.w800,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 结算时的数字。
  static const result = TextStyle(
    color: accent,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 舞台说明。
  static const body = TextStyle(color: caption, fontSize: 16, height: 1.4);

  /// 更短的舞台说明。
  static const hint = TextStyle(color: caption, fontSize: 13, height: 1.4);

  /// 主按钮。最小高度 48，圆角 8。
  static final button = FilledButton.styleFrom(
    backgroundColor: accent,
    foregroundColor: onAccent,
    minimumSize: const Size(160, 48),
    padding: const EdgeInsets.symmetric(horizontal: 24),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
  );
}

/// 把秒数收成一位小数。负数和非法值显示为 0.0。
String formatSeconds(double seconds) {
  final safe = seconds.isFinite ? math.max(0, seconds) : 0.0;
  return safe.toStringAsFixed(1);
}

/// 倒计时收成分:秒。75 秒显示为 1:15。
String formatClock(double seconds) {
  final safe = seconds.isFinite ? math.max(0, seconds) : 0.0;
  final whole = safe.round();
  final minutes = whole ~/ 60;
  final remain = whole % 60;
  return '$minutes:${remain.toString().padLeft(2, '0')}';
}

/// 半径是整数时不带小数，否则保留一位。
String formatSize(double value) {
  final safe = value.isFinite ? value : 0.0;
  final rounded = safe.roundToDouble();
  if ((safe - rounded).abs() < 0.05) {
    return '${rounded.toInt()}';
  }
  return safe.toStringAsFixed(1);
}
