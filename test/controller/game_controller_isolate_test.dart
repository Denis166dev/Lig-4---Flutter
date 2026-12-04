import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/ai/heuristic_ai.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/player.dart';

void main() {
  test('com runCpuInIsolate a CPU joga fora da thread principal', () async {
    final controller = GameController(
      cpu: HeuristicAI(),
      cpuDelay: Duration.zero,
    );

    await controller.playHuman(3);

    expect(controller.board.moveCount, 2);
    expect(controller.board.cellAt(5, 3), Player.human);
    expect(controller.board.cellAt(4, 3), Player.cpu);
    expect(controller.currentPlayer, Player.human);
    expect(controller.isCpuThinking, isFalse);
  });
}
