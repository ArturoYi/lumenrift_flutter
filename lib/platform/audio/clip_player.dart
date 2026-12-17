/// 一条音频通道。
///
/// 正式实现直接封装 flame_audio：背景音乐用 Bgm，音效用 FlameAudio.play。
/// 游戏侧只依赖 AudioScope，不依赖 Flame。测试注入不触碰设备的实现。
/// [dispose] 之后不得再调用其他方法。
abstract interface class ClipPlayer {
  /// 播放 `assets/` 下的 [assetPath]。
  ///
  /// [volume] 取值 0 到 1。[loop] 为真时循环，否则播完停止。
  /// [position] 不为空时从该位置开始。
  Future<void> playAsset(
    String assetPath, {
    required double volume,
    required bool loop,
    Duration? position,
  });

  /// 暂停并保留播放头。
  Future<void> pause();

  /// 当前播放位置。尚未开播或播放器无法提供时返回 `null`。
  Future<Duration?> currentPosition();

  /// 从暂停处继续。
  Future<void> resume();

  /// 把播放头移到 [position]。
  Future<void> seek(Duration position);

  /// 立即改音量，不中断播放。[volume] 取值 0 到 1。
  Future<void> setVolume(double volume);

  /// 停止并把播放头回到开头。
  Future<void> stop();

  /// 释放底层播放器。
  Future<void> dispose();
}
