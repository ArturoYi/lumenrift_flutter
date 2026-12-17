import 'rng.dart';

/// 一次滑动的方向。原点在左上角，行向下增大，列向右增大。
enum Direction { left, right, up, down }

/// 画面上的一种位移。
enum TileMotionKind {
  /// 原方块滑到新格子。
  slide,

  /// 被合并吃掉的方块，滑向合成格后消失。
  mergeSource,

  /// 合成出来的新方块，在滑到位之后弹一下。
  mergeResult,

  /// 这一步结束后出现的新方块。
  spawn,
}

/// 棋盘上的一块。
///
/// [id] 只给动画追踪用，不参与比较和合并。[mergedFrom] 只在这一步的
/// 结果里短暂存在，写回棋盘前会清掉，避免撤销或重绘时再播一次合成。
class Tile {
  /// [value] 是 2 的幂，最小 2。[row] 和 [col] 从 0 开始。
  const Tile({
    required this.id,
    required this.value,
    required this.row,
    required this.col,
    this.mergedFrom,
  });

  /// 自增身份。
  final int id;

  /// 方块上的数字。
  final int value;

  /// 行，0 在最上。
  final int row;

  /// 列，0 在最左。
  final int col;

  /// 这一步由哪两块合成。没有合成时为 `null`。
  final (int, int)? mergedFrom;

  /// 换一格，其余字段不动。
  Tile placed(int row, int col) {
    return Tile(
      id: id,
      value: value,
      row: row,
      col: col,
      mergedFrom: mergedFrom,
    );
  }
}

/// 一块在这一步里的起点和终点。
class TileMotion {
  /// [fromRow] 与 [toRow] 相同表示它不发生位移。
  const TileMotion({
    required this.id,
    required this.value,
    required this.fromRow,
    required this.fromCol,
    required this.toRow,
    required this.toCol,
    required this.kind,
  });

  /// 对应 [Tile.id]。
  final int id;

  /// 绘制用的数字。
  final int value;

  /// 起点行。
  final int fromRow;

  /// 起点列。
  final int fromCol;

  /// 终点行。
  final int toRow;

  /// 终点列。
  final int toCol;

  /// 这一段动画怎么播。
  final TileMotionKind kind;
}

/// 一次 [Twenty48Match.move] 的结果。
class MoveOutcome {
  /// 有效移动。[motions] 里包含滑动、合成和新出现的方块。
  const MoveOutcome({
    required this.moved,
    required this.gained,
    required this.bestGrew,
    required this.reachedWin,
    required this.ended,
    required this.spawnedId,
    required this.motions,
  });

  /// 棋盘没有变化。不生成、不加分、不记步，也不记入撤销。
  const MoveOutcome.rejected()
    : moved = false,
      gained = 0,
      bestGrew = false,
      reachedWin = false,
      ended = false,
      spawnedId = null,
      motions = const [];

  /// 棋盘和移动前不同。
  final bool moved;

  /// 这一步合成得到的分数。没合成时为 0。
  final int gained;

  /// 这一步让最高分变大。
  final bool bestGrew;

  /// 这一步第一次出现 2048。
  final bool reachedWin;

  /// 生成新方块之后已经无法再移动。
  final bool ended;

  /// 新方块的 [Tile.id]。无效移动时为 `null`。
  final int? spawnedId;

  /// 按绘制顺序排列的动画。
  final List<TileMotion> motions;
}

/// 埋点回调。没有接入统计服务时可以不传。
typedef Twenty48Log = void Function(String name, Map<String, Object?> data);

/// 有效移动前的棋盘和步数。分数不在这里。
class _Undo {
  const _Undo(this.tiles, this.moves);

  final List<Tile> tiles;
  final int moves;
}

/// 一局 2048。
///
/// 四个方向都先转成向左，再走同一套压缩和合并。
/// 向左不做变换；向右把每行倒序；向上转置；向下先转置再倒序。
/// 转回去之后才写回坐标。这样合并只实现一次。
///
/// 一次有效移动的顺序是：压栈、滑动、合并、再压紧、加分、步数加一、
/// 在随机空位生成一块。无效移动在生成之前返回，棋盘保持原样。
/// 撤销只退回棋盘和步数，分数与最高分留在原地。
class Twenty48Match {
  /// 开一局。空棋盘会先放两块。
  ///
  /// 传入 [tiles] 时按给定局面开始，不再发牌。空列表也视为开新局。
  Twenty48Match({
    Rng? rng,
    this.log,
    int best = 0,
    List<Tile>? tiles,
    int score = 0,
    int moves = 0,
    int undos = undoBudget,
    bool winShown = false,
    int nextId = 1,
  }) : _rng = rng ?? MathRng(),
       _nextId = nextId < 1 ? 1 : nextId {
    this.best = best < 0 ? 0 : best;
    if (tiles == null || tiles.isEmpty) {
      _tiles = [];
      this.score = 0;
      this.moves = 0;
      _undos = undoBudget;
      _spawn();
      _spawn();
      _refreshFlags(winShown: false);
      _log('game_start', const {});
      return;
    }
    _tiles = [for (final tile in tiles) tile.placed(tile.row, tile.col)];
    this.score = score < 0 ? 0 : score;
    this.moves = moves < 0 ? 0 : moves;
    _undos = undos.clamp(0, undoBudget);
    final highest = _tiles.fold<int>(
      0,
      (max, tile) => tile.id > max ? tile.id : max,
    );
    if (_nextId <= highest) {
      _nextId = highest + 1;
    }
    _refreshFlags(winShown: winShown);
  }

  /// 一局可以撤销的次数。
  static const undoBudget = 3;

  /// 撤销栈最多保留的步数，和 [undoBudget] 一样。
  static const undoDepth = 3;

  /// 出现这个数字时弹出胜利，但本局不结束。
  static const winValue = 2048;

  /// 边长。
  static const size = 4;

  final Rng _rng;

  /// 埋点。测试用来收集事件，正式对局可以不接。
  final Twenty48Log? log;

  List<Tile> _tiles = [];
  final List<_Undo> _undo = [];
  int _nextId;
  int _undos = undoBudget;

  /// 当前方块。调用方不要改这个列表。
  List<Tile> get tiles => _tiles;

  /// 本局得分。只增不减，撤销也不会把它降下来。
  int score = 0;

  /// 历史最高分。重开和撤销都不清零。
  int best = 0;

  /// 有效移动的次数。
  int moves = 0;

  /// 已经出现过 2048。
  bool won = false;

  /// 胜利层已经给玩家看过。继续之后保持为真，4096 不再弹。
  bool winShown = false;

  /// 棋盘已满，并且没有相邻的同值方块。
  bool over = false;

  /// 这一局还剩几次撤销。
  int get undosLeft => _undos;

  /// 现在按撤销会不会退回一步。
  bool get canUndo => _undos > 0 && _undo.isNotEmpty;

  /// 棋盘上最大的数字。空棋盘时为 0。
  int get maxTile {
    var max = 0;
    for (final tile in _tiles) {
      if (tile.value > max) {
        max = tile.value;
      }
    }
    return max;
  }

  /// 朝 [direction] 走一步。
  ///
  /// 已经结束的对局直接拒绝。棋盘没有变化时也不生成新方块。
  MoveOutcome move(Direction direction) {
    if (over) {
      return const MoveOutcome.rejected();
    }
    final before = _tiles;
    final idMark = _nextId;
    final grid = List.generate(
      size,
      (_) => List<Tile?>.filled(size, null),
      growable: false,
    );
    for (final tile in before) {
      final (row, column) = _forward(direction, tile.row, tile.col);
      if (grid[row][column] != null) {
        throw StateError('方块重叠');
      }
      grid[row][column] = tile;
    }

    final kept = <Tile>[];
    var gained = 0;
    var moved = false;
    for (var row = 0; row < size; row++) {
      final line = <Tile?>[
        for (var column = 0; column < size; column++) grid[row][column],
      ];
      final slid = _slideLeft(line);
      gained += slid.gained;
      for (var column = 0; column < size; column++) {
        final piece = slid.line[column];
        final source = line[column];
        if (piece?.id != source?.id || piece?.value != source?.value) {
          moved = true;
        }
        if (piece == null) {
          continue;
        }
        final (boardRow, boardColumn) = _back(direction, row, column);
        kept.add(piece.placed(boardRow, boardColumn));
      }
    }

    if (!moved) {
      _nextId = idMark;
      _log('invalid_move', {'direction': direction.name});
      return const MoveOutcome.rejected();
    }

    final origin = {for (final tile in before) tile.id: tile};
    final motions = <TileMotion>[];
    for (final tile in kept) {
      final from = origin[tile.id];
      if (from == null) {
        continue;
      }
      motions.add(
        TileMotion(
          id: tile.id,
          value: tile.value,
          fromRow: from.row,
          fromCol: from.col,
          toRow: tile.row,
          toCol: tile.col,
          kind: TileMotionKind.slide,
        ),
      );
    }
    for (final tile in kept) {
      final merged = tile.mergedFrom;
      if (merged == null) {
        continue;
      }
      final first = origin[merged.$1]!;
      final second = origin[merged.$2]!;
      motions.add(
        TileMotion(
          id: first.id,
          value: first.value,
          fromRow: first.row,
          fromCol: first.col,
          toRow: tile.row,
          toCol: tile.col,
          kind: TileMotionKind.mergeSource,
        ),
      );
      motions.add(
        TileMotion(
          id: second.id,
          value: second.value,
          fromRow: second.row,
          fromCol: second.col,
          toRow: tile.row,
          toCol: tile.col,
          kind: TileMotionKind.mergeSource,
        ),
      );
      motions.add(
        TileMotion(
          id: tile.id,
          value: tile.value,
          fromRow: tile.row,
          fromCol: tile.col,
          toRow: tile.row,
          toCol: tile.col,
          kind: TileMotionKind.mergeResult,
        ),
      );
    }

    _undo.add(_Undo(before, moves));
    if (_undo.length > undoDepth) {
      _undo.removeAt(0);
    }
    _tiles = [
      for (final tile in kept)
        Tile(id: tile.id, value: tile.value, row: tile.row, col: tile.col),
    ];
    score += gained;
    final bestGrew = score > best;
    if (bestGrew) {
      best = score;
    }
    moves += 1;
    final spawned = _spawn();
    motions.add(
      TileMotion(
        id: spawned.id,
        value: spawned.value,
        fromRow: spawned.row,
        fromCol: spawned.col,
        toRow: spawned.row,
        toCol: spawned.col,
        kind: TileMotionKind.spawn,
      ),
    );

    final reachedWin = !won && _tiles.any((tile) => tile.value >= winValue);
    if (reachedWin) {
      won = true;
    }
    final ended = !canMove(_tiles);
    if (ended) {
      over = true;
    }

    _log('move', {'direction': direction.name, 'board_density': _tiles.length});
    for (final tile in kept) {
      if (tile.mergedFrom != null) {
        _log('merge', {'value': tile.value});
      }
    }
    if (reachedWin) {
      _log('win_2048', {'score': score});
    }
    if (ended) {
      _log('game_over', {'score': score, 'max_tile': maxTile, 'moves': moves});
    }

    return MoveOutcome(
      moved: true,
      gained: gained,
      bestGrew: bestGrew,
      reachedWin: reachedWin,
      ended: ended,
      spawnedId: spawned.id,
      motions: motions,
    );
  }

  /// 退回上一步的棋盘和步数。
  ///
  /// 分数、最高分不动。没有快照或次数用完时返回 `false`。
  /// 退回之后按棋盘重算胜负：2048 消失则胜利可以再次出现。
  bool undo() {
    if (!canUndo) {
      return false;
    }
    final snap = _undo.removeLast();
    _tiles = snap.tiles;
    moves = snap.moves;
    _undos -= 1;
    _refreshFlags(winShown: winShown);
    _log('undo', {'undos': _undos});
    return true;
  }

  /// 玩家选择继续挑战。胜利标记留着，避免 4096 再次弹层。
  void acknowledgeWin() {
    if (won) {
      winShown = true;
    }
  }

  /// 重开一局。最高分保留，撤销次数回到 [undoBudget]。
  void restart() {
    _log('restart', const {});
    score = 0;
    moves = 0;
    _undos = undoBudget;
    _undo.clear();
    _tiles = [];
    _spawn();
    _spawn();
    _refreshFlags(winShown: false);
    _log('game_start', const {});
  }

  void _refreshFlags({required bool winShown}) {
    won = _tiles.any((tile) => tile.value >= winValue);
    this.winShown = won && winShown;
    over = !canMove(_tiles);
  }

  Tile _spawn() {
    final empties = <(int, int)>[];
    final occupied = <(int, int)>{
      for (final tile in _tiles) (tile.row, tile.col),
    };
    for (var row = 0; row < size; row++) {
      for (var column = 0; column < size; column++) {
        if (!occupied.contains((row, column))) {
          empties.add((row, column));
        }
      }
    }
    final spot = empties[_rng.nextInt(empties.length)];
    final value = _rng.nextInt(10) == 0 ? 4 : 2;
    final tile = Tile(id: _nextId++, value: value, row: spot.$1, col: spot.$2);
    _tiles = [..._tiles, tile];
    return tile;
  }

  /// 向左压缩并合并一行。空位用 `null`。
  ///
  /// 每块最多参与一次合并，合成结果留在靠左的那一格，本行不再继续吃。
  /// 得分是每个合成结果的数值。
  ({List<Tile?> line, int gained}) _slideLeft(List<Tile?> line) {
    final compact = [for (final tile in line) ?tile];
    final out = <Tile?>[];
    var gained = 0;
    for (var index = 0; index < compact.length; index++) {
      final current = compact[index];
      if (index + 1 < compact.length &&
          current.value == compact[index + 1].value) {
        final other = compact[index + 1];
        final value = current.value * 2;
        out.add(
          Tile(
            id: _nextId++,
            value: value,
            row: current.row,
            col: current.col,
            mergedFrom: (current.id, other.id),
          ),
        );
        gained += value;
        index++;
      } else {
        out.add(current);
      }
    }
    while (out.length < size) {
      out.add(null);
    }
    return (line: out, gained: gained);
  }

  void _log(String name, Map<String, Object?> data) => log?.call(name, data);
}

/// 还有空位，或者上下左右有相邻同值，就可以再走。
bool canMove(List<Tile> tiles) {
  final grid = List.generate(
    Twenty48Match.size,
    (_) => List<int>.filled(Twenty48Match.size, 0),
    growable: false,
  );
  for (final tile in tiles) {
    grid[tile.row][tile.col] = tile.value;
  }
  for (var row = 0; row < Twenty48Match.size; row++) {
    for (var column = 0; column < Twenty48Match.size; column++) {
      final value = grid[row][column];
      if (value == 0) {
        return true;
      }
      if (column + 1 < Twenty48Match.size && value == grid[row][column + 1]) {
        return true;
      }
      if (row + 1 < Twenty48Match.size && value == grid[row + 1][column]) {
        return true;
      }
    }
  }
  return false;
}

/// 把棋盘坐标转成「向左滑」那一套坐标。
(int, int) _forward(Direction direction, int row, int column) {
  return switch (direction) {
    Direction.left => (row, column),
    Direction.right => (row, Twenty48Match.size - 1 - column),
    Direction.up => (column, row),
    Direction.down => (column, Twenty48Match.size - 1 - row),
  };
}

/// [_forward] 的逆变换。
(int, int) _back(Direction direction, int row, int column) {
  return switch (direction) {
    Direction.left => (row, column),
    Direction.right => (row, Twenty48Match.size - 1 - column),
    Direction.up => (column, row),
    Direction.down => (Twenty48Match.size - 1 - column, row),
  };
}
