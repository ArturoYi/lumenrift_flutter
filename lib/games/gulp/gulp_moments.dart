import 'rules/city_plan.dart';
import 'rules/city_run.dart';

/// 音效键。与模块清单里的键一致。
abstract final class GulpSfx {
  /// 吞下一件普通物件。
  static const swallow = 'swallow';

  /// 太大的东西开始在洞沿晃。
  static const wobble = 'wobble';

  /// 出租车翻进洞里。
  static const taxi = 'taxi';

  /// 摩天大楼开始倾倒。
  static const tower = 'tower';

  /// 大楼倒完。
  static const win = 'win';

  /// 时间耗尽。
  static const timeout = 'timeout';
}

/// 盖在城区上的短字幕。
enum GulpCallout {
  /// 出租车第一次因为太大而晃。
  taxiWobble,

  /// 出租车掉进去了。
  taxi,

  /// 摩天大楼开始倾倒。
  tower,

  /// 大楼倒完。
  win,

  /// 时间到，还没咬住大楼。
  shortfall,
}

/// 一拍要播出的声音和字幕。
class GulpMoment {
  /// [sounds] 按播放顺序。[callout] 为空则不换当前字幕。
  const GulpMoment({
    this.sounds = const <String>[],
    this.callout,
    this.seconds = 0,
  });

  /// 这一拍要播的音效键。
  final List<String> sounds;

  /// 要盖上的字幕。为空表示维持原来的字幕。
  final GulpCallout? callout;

  /// [callout] 停留的秒数。
  final double seconds;
}

/// 把一拍积分翻译成玩家听得见、看得见的里程碑。
///
/// 城区只报告吞下、开始晃、终局、胜利和超时。
/// 出租车第一次晃写「太大了」，掉进去时再补上「现在够了」。
class GulpMoments {
  /// 「太大了」停留的秒数。
  static const wobbleSeconds = 1.1;

  /// 「现在够了」停留的秒数。
  static const taxiSeconds = 1.6;

  /// 「摩天大楼」停留的秒数。倾倒本身更长，字先收掉。
  static const towerSeconds = 1.6;

  /// 胜负字幕停留的秒数。
  static const resultSeconds = 1.4;

  var _taxiNoted = false;

  /// 新的一局。出租车的晃动字幕可以再次出现。
  void reset() {
    _taxiNoted = false;
  }

  /// 读这一拍的事实，返回要播出的声音和字幕。
  ///
  /// 同一拍里终局、胜利或超时盖过出租车字幕。
  /// 大楼倒完不再另播一声普通吞噬。
  GulpMoment take(CityStep step) {
    final sounds = <String>[];
    GulpCallout? callout;
    var seconds = 0.0;

    for (final hit in step.swallowed) {
      if (hit.role == PropRole.taxi) {
        sounds.add(GulpSfx.taxi);
        callout = GulpCallout.taxi;
        seconds = taxiSeconds;
      } else if (hit.role != PropRole.tower) {
        sounds.add(GulpSfx.swallow);
      }
    }
    for (final hit in step.wobbles) {
      sounds.add(GulpSfx.wobble);
      if (hit.role == PropRole.taxi && !_taxiNoted) {
        _taxiNoted = true;
        callout ??= GulpCallout.taxiWobble;
        if (callout == GulpCallout.taxiWobble) {
          seconds = wobbleSeconds;
        }
      }
    }
    if (step.finale) {
      sounds.add(GulpSfx.tower);
      callout = GulpCallout.tower;
      seconds = towerSeconds;
    }
    if (step.won) {
      sounds.add(GulpSfx.win);
      callout = GulpCallout.win;
      seconds = resultSeconds;
    }
    if (step.timedOut) {
      sounds.add(GulpSfx.timeout);
      callout = GulpCallout.shortfall;
      seconds = resultSeconds;
    }
    return GulpMoment(sounds: sounds, callout: callout, seconds: seconds);
  }
}
