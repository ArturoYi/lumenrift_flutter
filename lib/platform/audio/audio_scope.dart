part of 'audio_bus.dart';

/// 一次进入某款游戏期间的播放时钟。
///
/// 进入时由 [AudioBus.open] 创建，离开页面时 [dispose]。
/// [token] 标识这次访问。开播的异步操作若在完成后发现本对象已不是当前访问，
/// 会立刻停止，避免把声音留给下一次进入。
class AudioScope {
  AudioScope._(this.bus, this.manifest, this.token, this._createPlayer);

  /// 创建本对象的总线，音量从这里读取。
  final AudioBus bus;

  /// 这次访问允许播放的资源。键由游戏约定。
  final AudioManifest manifest;

  /// 这次访问的序号。过期的异步回调用它对照 [active]。
  final int token;

  final ClipPlayer Function() _createPlayer;
  final List<ClipPlayer> _owned = [];
  final Set<String> _missing = {};
  final List<ClipPlayer> _sfx = [];

  ClipPlayer? _bgm;
  var _sfxCursor = 0;
  var _retired = false;
  var _gamePaused = false;
  var _systemPaused = false;
  var _holding = false;
  Duration? _position;

  /// 同时存在的音效播放器数量。超出后轮转复用。
  static const _sfxPoolSize = 3;

  /// 尚未 [dispose]，且仍是 [bus] 的当前访问。
  bool get active => !_retired && bus.isCurrent(this);

  /// 预读 [manifest] 中的资源。
  ///
  /// 加载失败的路径记入内部集合，之后的播放直接跳过。
  /// 预读过程中若本访问已失效，立即停止后续加载。
  Future<void> prepare() async {
    for (final path in manifest.paths) {
      if (!active) {
        return;
      }
      try {
        await rootBundle.load('assets/$path');
      } catch (_) {
        _missing.add(path);
      }
    }
  }

  /// 循环播放 [key] 对应的背景音乐。
  ///
  /// 未知键、资源已确认缺失，或本访问已失效时不播放。
  /// 若开播完成时游戏或系统已要求暂停，会立刻挂起并记下播放头。
  Future<void> playBgm(String key) async {
    final path = manifest.bgm[key];
    if (path == null || !active || _missing.contains(path)) {
      return;
    }
    final player = _bgm ??= _own(_createPlayer());
    try {
      await player.playAsset(path, volume: bus.musicVolume, loop: true);
    } catch (_) {
      _missing.add(path);
      return;
    }
    if (!active) {
      await player.stop();
      return;
    }
    if (_gamePaused || _systemPaused) {
      await _hold();
    }
  }

  /// 播放一次 [key] 对应的音效。
  ///
  /// 音量为 0、键未知、资源缺失或访问已失效时不播放。
  /// 最多同时使用 3 个播放器，用尽后复用最早的那个。
  Future<void> playSfx(String key) async {
    final path = manifest.sfx[key];
    if (path == null ||
        !active ||
        bus.sfxVolume <= 0 ||
        _missing.contains(path)) {
      return;
    }
    final player = _takeSfx();
    try {
      await player.playAsset(path, volume: bus.sfxVolume, loop: false);
    } catch (_) {
      _missing.add(path);
      return;
    }
    if (!active) {
      await player.stop();
    }
  }

  /// 进入游戏内暂停，并与系统挂起共用同一播放头。
  Future<void> pause() async {
    _gamePaused = true;
    await _hold();
  }

  /// 结束游戏内暂停。系统仍挂起时不会恢复播放。
  Future<void> resume() async {
    _gamePaused = false;
    await _release();
  }

  /// 标记系统挂起，暂停背景音乐并记下当前位置。
  Future<void> holdForSystem() async {
    _systemPaused = true;
    await _hold();
  }

  /// 结束系统挂起。游戏仍处于暂停时不会恢复播放。
  Future<void> releaseFromSystem() async {
    _systemPaused = false;
    await _release();
  }

  /// 把 [AudioBus.musicVolume] 和 [AudioBus.sfxVolume] 写到已创建的播放器。
  ///
  /// 本访问已失效时不做任何事。
  Future<void> applyVolumes() async {
    if (!active) {
      return;
    }
    await _bgm?.setVolume(bus.musicVolume);
    for (final player in _sfx) {
      await player.setVolume(bus.sfxVolume);
    }
  }

  /// 标记失效、从总线摘下，并停止、释放本访问创建的全部播放器。
  ///
  /// 可重复调用。播放器的停止和释放不等待完成。
  void dispose() {
    if (_retired) {
      return;
    }
    _retired = true;
    bus.detach(this);
    for (final player in _owned) {
      unawaited(player.stop());
      unawaited(player.dispose());
    }
  }

  /// 记下背景音乐位置并暂停。游戏暂停与系统挂起只需挂起一次。
  Future<void> _hold() async {
    final player = _bgm;
    if (player == null || _holding || (!_gamePaused && !_systemPaused)) {
      return;
    }
    _holding = true;
    _position = await player.currentPosition();
    if (!active) {
      return;
    }
    await player.pause();
  }

  /// 仅当游戏和系统都不再要求暂停时，回到挂起前的位置并继续。
  Future<void> _release() async {
    if (_gamePaused || _systemPaused || !_holding || !active) {
      return;
    }
    _holding = false;
    final player = _bgm;
    final position = _position;
    if (player == null) {
      return;
    }
    if (position != null) {
      await player.seek(position);
    }
    if (!active || _gamePaused || _systemPaused) {
      return;
    }
    await player.resume();
  }

  /// 取一个音效播放器。池未满时新建，满了则按顺序复用。
  ClipPlayer _takeSfx() {
    if (_sfx.length < _sfxPoolSize) {
      final player = _own(_createPlayer());
      _sfx.add(player);
      return player;
    }
    final player = _sfx[_sfxCursor % _sfxPoolSize];
    _sfxCursor = (_sfxCursor + 1) % _sfxPoolSize;
    return player;
  }

  ClipPlayer _own(ClipPlayer player) {
    _owned.add(player);
    return player;
  }
}
