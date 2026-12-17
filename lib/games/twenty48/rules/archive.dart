import 'dart:convert';

import 'match.dart';
import 'rng.dart';

/// 存档版本。对不上就丢掉这一局，只留最高分。
const archiveVersion = 1;

/// 从进度文本里读出来的一局。
///
/// [match] 为空表示没有可恢复的棋盘，调用方用 [best] 开新局。
class LoadedBoard {
  /// [best] 至少为 0。
  const LoadedBoard({required this.best, this.match});

  /// 单独保留的最高分。重开和坏档都不清它。
  final int best;

  /// 可恢复的对局。版本不对、棋盘坏了或还没有存档时为 `null`。
  final Twenty48Match? match;
}

/// 每累计 3 次有效移动写一次盘。终局、重开和离开页面另走强制写入。
class SaveGate {
  var _steps = 0;

  /// 记一步。凑满 3 步时返回 `true` 并重新计数。
  bool tick() {
    _steps++;
    if (_steps >= 3) {
      _steps = 0;
      return true;
    }
    return false;
  }

  /// 强制写入之后把计数清掉，避免下一步又立刻写一次。
  void reset() => _steps = 0;
}

/// 把 [match] 编成进度文本。
///
/// 撤销栈不写入。最高分和剩余撤销次数写在棋盘旁边。
String encodeBoard(Twenty48Match match) {
  return jsonEncode({
    'version': archiveVersion,
    'best': match.best,
    'game': {
      'score': match.score,
      'moves': match.moves,
      'undos': match.undosLeft,
      'winShown': match.winShown,
      'nextId': _nextIdOf(match),
      'tiles': [
        for (final tile in match.tiles)
          {
            'id': tile.id,
            'value': tile.value,
            'row': tile.row,
            'col': tile.col,
          },
      ],
    },
  });
}

/// 解析进度文本。
///
/// 空文本开新局。[raw] 不是合法 JSON 时，尽量从原文里抠出最高分，其余丢掉。
/// 版本不是 [archiveVersion]，或棋盘有重叠、越界、非法数字时，同样只留最高分。
LoadedBoard decodeBoard(String? raw, {Rng? rng, Twenty48Log? log}) {
  if (raw == null || raw.isEmpty) {
    return const LoadedBoard(best: 0);
  }
  final salvaged = _salvageBest(raw);
  Object? data;
  try {
    data = jsonDecode(raw);
  } catch (_) {
    return LoadedBoard(best: salvaged);
  }
  if (data is! Map) {
    return LoadedBoard(best: salvaged);
  }
  final best = _nonNegative(data['best']) ?? salvaged;
  if (data['version'] != archiveVersion) {
    return LoadedBoard(best: best);
  }
  final game = data['game'];
  if (game is! Map) {
    return LoadedBoard(best: best);
  }
  final tiles = _tilesOf(game['tiles']);
  if (tiles == null) {
    return LoadedBoard(best: best);
  }
  return LoadedBoard(
    best: best,
    match: Twenty48Match(
      rng: rng,
      log: log,
      best: best,
      tiles: tiles,
      score: _nonNegative(game['score']) ?? 0,
      moves: _nonNegative(game['moves']) ?? 0,
      undos: _nonNegative(game['undos']) ?? Twenty48Match.undoBudget,
      winShown: game['winShown'] == true,
      nextId: _nonNegative(game['nextId']) ?? 1,
    ),
  );
}

/// 存档里的 `nextId`。对局自己会在装载时抬到最大 id 之上，这里只是记一个起点。
int _nextIdOf(Twenty48Match match) {
  var next = 1;
  for (final tile in match.tiles) {
    if (tile.id >= next) {
      next = tile.id + 1;
    }
  }
  return next;
}

List<Tile>? _tilesOf(Object? raw) {
  if (raw is! List || raw.isEmpty) {
    return null;
  }
  final tiles = <Tile>[];
  final seen = <(int, int)>{};
  final ids = <int>{};
  for (final item in raw) {
    if (item is! Map) {
      return null;
    }
    final id = _nonNegative(item['id']);
    final value = _nonNegative(item['value']);
    final row = _nonNegative(item['row']);
    final col = _nonNegative(item['col']);
    if (id == null ||
        value == null ||
        row == null ||
        col == null ||
        row >= Twenty48Match.size ||
        col >= Twenty48Match.size ||
        !_powerOfTwo(value) ||
        !ids.add(id) ||
        !seen.add((row, col))) {
      return null;
    }
    tiles.add(Tile(id: id, value: value, row: row, col: col));
  }
  return tiles;
}

bool _powerOfTwo(int value) {
  return value >= 2 && value <= 131072 && value & (value - 1) == 0;
}

int? _nonNegative(Object? value) {
  if (value is int && value >= 0) {
    return value;
  }
  if (value is num && value >= 0 && value == value.roundToDouble()) {
    return value.toInt();
  }
  return null;
}

int _salvageBest(String raw) {
  final match = RegExp(r'"best"\s*:\s*(\d{1,9})').firstMatch(raw);
  if (match == null) {
    return 0;
  }
  return int.tryParse(match.group(1)!) ?? 0;
}
