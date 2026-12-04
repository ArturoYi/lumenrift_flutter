# Lumenrift-Flutter

多平台游戏合集。壳负责目录、路由、主题、语言和音频；每款游戏是一个模块。

本地 SDK 由 FVM 锁定。运行：

```bash
fvm flutter run
```

## 加一款游戏

1. 在 `lib/games/<id>/` 实现 `GameModule`。需要画面循环时导入 `package:lumenrift_flutter/games/engine.dart`。
2. 把音频和图片放进 `assets/games/<id>/`，并在 `pubspec.yaml` 登记这两个目录。
3. 在 `lib/games/game_catalog.dart` 的 `gameCatalog` 里注册。

方向圆盘和动作键在 `lib/kit/controls/`。游戏通过 `GameSession.audio` 播放，不直接创建播放器。
