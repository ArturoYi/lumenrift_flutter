/// 一款游戏的音频清单。
///
/// 路径相对于 `assets/`，不含该前缀。
/// [bgm] 和 [sfx] 的键由游戏自己约定，值是资源路径。
class AudioManifest {
  const AudioManifest({this.bgm = const {}, this.sfx = const {}});

  /// 背景音乐：逻辑键到资源路径。同一时刻只循环其中一首。
  final Map<String, String> bgm;

  /// 音效：逻辑键到资源路径。可以重叠播放。
  final Map<String, String> sfx;

  /// 清单里出现的全部资源路径，已去重。供预载扫描使用。
  Iterable<String> get paths => {...bgm.values, ...sfx.values};
}
