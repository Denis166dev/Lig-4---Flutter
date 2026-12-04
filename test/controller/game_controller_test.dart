import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/ai/cpu_player.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/game_state.dart';
import 'package:lig4/core/player.dart';

/// CPU de mentira: devolve as colunas da lista, na ordem.
class ScriptedCpu implements CpuStrategy {
  ScriptedCpu(this.columns);

  final List<int> columns;
  int _next = 0;

  @override
  int chooseColumn(Board board) => columns[_next++];
}

/// CPU de mentira: sempre a primeira coluna válida.
class FirstColumnCpu implements CpuStrategy {
  @override
  int chooseColumn(Board board) => board.validColumns().first;
}

GameController buildController(CpuStrategy cpu) {
  return GameController(
    cpu: cpu,
    cpuDelay: Duration.zero,
    runCpuInIsolate: false,
  );
}

void main() {
  test('partida nova: vez do humano e status playing', () {
    final controller = buildController(FirstColumnCpu());

    expect(controller.currentPlayer, Player.human);
    expect(controller.status, GameStatus.playing);
    expect(controller.board.moveCount, 0);
    expect(controller.winningCells, isEmpty);
    expect(controller.isCpuThinking, isFalse);
    expect(controller.lastMove, isNull);
  });

  test(
    'após jogada humana válida a CPU joga e a vez volta ao humano',
    () async {
      final controller = buildController(FirstColumnCpu());
      var notifications = 0;
      controller.addListener(() => notifications++);

      await controller.playHuman(3);

      expect(controller.board.cellAt(5, 3), Player.human);
      expect(controller.board.cellAt(5, 0), Player.cpu);
      expect(controller.board.moveCount, 2);
      expect(controller.currentPlayer, Player.human);
      expect(controller.isCpuThinking, isFalse);
      expect(controller.lastMove, (row: 5, col: 0));
      expect(notifications, greaterThanOrEqualTo(2));
    },
  );

  test('toque durante isCpuThinking é ignorado', () async {
    final controller = buildController(FirstColumnCpu());

    final pending = controller.playHuman(0);
    expect(controller.isCpuThinking, isTrue);
    expect(controller.canPlay(1), isFalse);

    await controller.playHuman(1);
    await pending;

    expect(controller.board.moveCount, 2);
    expect(controller.board.cellAt(5, 1), isNull);
  });

  test('toque em coluna cheia é ignorado e não passa a vez', () async {
    final controller = buildController(ScriptedCpu([0, 0, 0]));
    for (var i = 0; i < 3; i++) {
      await controller.playHuman(0);
    }
    expect(controller.board.canDrop(0), isFalse);
    expect(controller.board.moveCount, 6);

    await controller.playHuman(0);

    expect(controller.board.moveCount, 6);
    expect(controller.currentPlayer, Player.human);
    expect(controller.status, GameStatus.playing);
  });

  test('nenhuma jogada é aceita após vitória', () async {
    final controller = buildController(ScriptedCpu([1, 1, 1]));
    for (var i = 0; i < 4; i++) {
      await controller.playHuman(0);
    }

    expect(controller.status, GameStatus.humanWon);
    expect(controller.winningCells, hasLength(4));
    expect(controller.canPlay(2), isFalse);

    await controller.playHuman(2);

    expect(controller.board.moveCount, 7);
    expect(controller.board.cellAt(5, 2), isNull);
  });

  test('onGameOver é chamado exatamente 1 vez por partida', () async {
    final controller = buildController(ScriptedCpu([1, 1, 1]));
    final results = <GameStatus>[];
    controller.onGameOver = results.add;

    for (var i = 0; i < 4; i++) {
      await controller.playHuman(0);
    }
    await controller.playHuman(2);
    await controller.playHuman(3);

    expect(results, [GameStatus.humanWon]);
  });

  test('newGame() durante a vez da CPU descarta a jogada dela', () async {
    final controller = buildController(ScriptedCpu([1]));

    final pending = controller.playHuman(3);
    expect(controller.isCpuThinking, isTrue);

    controller.newGame();
    await pending;

    expect(controller.board.moveCount, 0);
    expect(controller.isCpuThinking, isFalse);
    expect(controller.currentPlayer, Player.human);
    expect(controller.status, GameStatus.playing);
  });

  test(
    'newGame() limpa o placar da partida e devolve a vez ao humano',
    () async {
      final controller = buildController(ScriptedCpu([1, 1, 1]));
      for (var i = 0; i < 4; i++) {
        await controller.playHuman(0);
      }
      expect(controller.status, GameStatus.humanWon);

      controller.newGame();

      expect(controller.status, GameStatus.playing);
      expect(controller.winningCells, isEmpty);
      expect(controller.board.moveCount, 0);
      expect(controller.canPlay(0), isTrue);
    },
  );
}
