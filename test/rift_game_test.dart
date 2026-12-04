import 'package:flutter_test/flutter_test.dart';
import 'package:lumenrift_flutter/games/engine.dart';
import 'package:lumenrift_flutter/games/rift/components/drift_shard.dart';
import 'package:lumenrift_flutter/games/rift/lumenrift_game.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('core collects motes and loses a life to a rift', (tester) async {
    final game = LumenriftGame();
    await tester.pumpWidget(MaterialApp(home: GameWidget(game: game)));
    await tester.pump();

    game.beginRun();
    await tester.pump();

    game.world.add(
      DriftShard(
        position: game.core.position.clone(),
        velocity: Vector2.zero(),
        harmful: false,
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(game.score, 1);
    expect(game.lives, 3);

    game.world.add(
      DriftShard(
        position: game.core.position.clone(),
        velocity: Vector2.zero(),
        harmful: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(game.lives, 2);
    expect(game.phase, RunPhase.playing);
  });
}
