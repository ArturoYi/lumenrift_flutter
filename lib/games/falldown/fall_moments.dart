import 'dart:math' as math;

/// 音效键。与模块清单里的键一致。
abstract final class FallSfx {
  /// 收下金币。
  static const coin = 'coin';

  /// 红线正在逼近，会按间隔重复。
  static const catchUp = 'catchUp';

  /// 红线已经越过小球。
  static const gameOver = 'gameOver';

  /// 本局金币第一次超过开局时的最佳。
  static const newRecord = 'newRecord';
}

/// 盖在井上的短字幕。原作用一张图闪一下，这里用同一套字。
enum FallCallout {
  /// 分数跨档。地板已经换了明度，这行字只点明这一拍。
  level,

  /// 本局第一次超过开局时记下的最佳。
  record,

  /// 红线刚进入逼近范围。声音会重复，字只在进入时出现。
  closing,
}

/// 一拍要播出的声音和字幕。
class FallMoment {
  /// [sounds] 按播放顺序。[callout] 为空则不换当前字幕。
  const FallMoment({
    this.sounds = const <String>[],
    this.callout,
    this.seconds = 0,
    this.record = false,
  });

  /// 这一拍要播的音效键。
  final List<String> sounds;

  /// 要盖上的字幕。为空表示维持原来的字幕。
  final FallCallout? callout;

  /// [callout] 停留的秒数。
  final double seconds;

  /// 这一拍第一次超过开局时的最佳。
  final bool record;
}

/// 把一拍积分翻译成玩家听得见、看得见的里程碑。
///
/// 井只报告金币、升档、被追上，以及红线是否正在逼近。
/// 最佳、音效和字幕留在这里，规则不必认识存档。
/// 升档没有单独的音效：整井换地板明度就是那一下。
class FallMoments {
  /// 逼近期间每隔这么久再响一次，秒。
  static const catchRepeat = 1.25;

  /// 「升档」停留的秒数。
  static const levelSeconds = 1.0;

  /// 「新纪录」停留的秒数。
  static const recordSeconds = 1.4;

  /// 「红线逼近」停留的秒数。
  static const closingSeconds = 0.8;

  /// 这一局里已经报过破纪录。
  var recordNoted = false;

  var _inside = false;
  double _quiet = 0;

  /// 新的一局。破纪录可以再次发生。
  void reset() {
    recordNoted = false;
    _inside = false;
    _quiet = 0;
  }

  /// 读这一拍的事实，返回要播出的声音和字幕。
  ///
  /// [best] 是进入这一局时的纪录，局中不跟着分数改写。
  /// 同一拍又升档又破纪录时，字幕留给破纪录，地板仍会换色。
  /// 被追上时改播结束，不再播逼近。
  FallMoment take({
    required bool coin,
    required bool tierUp,
    required bool caught,
    required int score,
    required int best,
    required bool lineClosing,
    required double dt,
  }) {
    final sounds = <String>[];
    FallCallout? callout;
    var seconds = 0.0;
    final broke = !recordNoted && best > 0 && score > best;
    if (broke) {
      recordNoted = true;
    }

    if (coin && !caught) {
      sounds.add(FallSfx.coin);
    }
    if (tierUp && !broke) {
      callout = FallCallout.level;
      seconds = levelSeconds;
    }
    if (broke) {
      sounds.add(FallSfx.newRecord);
      callout = FallCallout.record;
      seconds = recordSeconds;
    }
    if (caught) {
      sounds.add(FallSfx.gameOver);
      _inside = false;
      return FallMoment(
        sounds: sounds,
        callout: callout,
        seconds: seconds,
        record: broke,
      );
    }

    final step = dt.isFinite && dt > 0 ? dt : 0.0;
    _quiet = math.max(0, _quiet - step);
    if (lineClosing) {
      if (!_inside) {
        _inside = true;
        callout ??= FallCallout.closing;
        if (callout == FallCallout.closing) {
          seconds = closingSeconds;
        }
      }
      if (_quiet <= 0) {
        _quiet = catchRepeat;
        sounds.add(FallSfx.catchUp);
      }
    } else {
      _inside = false;
    }

    return FallMoment(
      sounds: sounds,
      callout: callout,
      seconds: seconds,
      record: broke,
    );
  }
}
