import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 离开启动页时调用。启动页必须覆盖它。视图模型离开时才读取，不在构建时监听。
final splashFinishedProvider = Provider<VoidCallback>((ref) {
  throw StateError('启动页必须覆盖完成回调');
});

/// 启动页的进度。
///
/// 声明依赖 [splashFinishedProvider]，这样它会跟完成回调落在同一个容器里。
/// 视图监听它，离开页面后释放。
final splashViewModelProvider =
    NotifierProvider.autoDispose<SplashViewModel, SplashModel>(
      SplashViewModel.new,
      dependencies: [splashFinishedProvider],
    );

/// 启动页的视图状态：进度从 0 走到 1。
class SplashModel {
  /// [progress] 取值 0 到 1。
  const SplashModel({this.progress = 0});

  /// 停留进度。
  final double progress;
}

/// 启动页的 ViewModel。
///
/// 视图在挂上时调用 [bind]，按帧推进进度。
/// 走完或调用 [enter] 时只读取 [splashFinishedProvider] 一次。
class SplashViewModel extends Notifier<SplashModel> {
  /// 自动离开前的停留。
  static const hold = Duration(milliseconds: 2200);

  AnimationController? _holdClock;
  var _left = false;

  @override
  SplashModel build() {
    ref.onDispose(unbind);
    return const SplashModel();
  }

  /// 用视图提供的节拍开始停留。重复调用不会再开一个计时。
  void bind(TickerProvider vsync) {
    if (_holdClock != null || _left) {
      return;
    }
    final clock = AnimationController(vsync: vsync, duration: hold);
    _holdClock = clock;
    clock
      ..addListener(_onTick)
      ..addStatusListener(_onStatus)
      ..forward();
  }

  void _onTick() {
    final clock = _holdClock;
    if (clock == null || _left) {
      return;
    }
    state = SplashModel(progress: clock.value);
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _leave();
    }
  }

  /// 立刻离开。进度尚未走完时也会停掉计时。
  void enter() {
    _leave();
  }

  void _leave() {
    if (_left) {
      return;
    }
    _left = true;
    _holdClock?.stop();
    ref.read(splashFinishedProvider)();
  }

  /// 停掉节拍。可重复调用。视图销毁时节拍源还在，要先于节拍源释放。
  void unbind() {
    final clock = _holdClock;
    _holdClock = null;
    if (clock == null) {
      return;
    }
    clock
      ..removeListener(_onTick)
      ..removeStatusListener(_onStatus)
      ..dispose();
  }
}
