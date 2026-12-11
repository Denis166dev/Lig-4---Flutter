import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lig4/ai/cpu_player.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/data/score_repository.dart';

/// CPU de teste: sempre joga na mesma coluna.
class _FixedColumnCpu implements CpuStrategy {
  _FixedColumnCpu(this.column);

  final int column;

  @override
  int chooseColumn(Board board) => column;
}

Future<(GameController, SharedPreferences)> _build([
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final controller = GameController(
    cpu: _FixedColumnCpu(1),
    cpuDelay: Duration.zero,
    runCpuInIsolate: false,
    scoreRepository: ScoreRepository(prefs),
  );
  addTearDown(controller.dispose);
  return (controller, prefs);
}

/// Humano empilha 4 na coluna 0; a CPU joga só na coluna 1.
Future<void> _humanWins(GameController controller) async {
  for (var i = 0; i < 4; i++) {
    await controller.playHuman(0);
  }
}

/// A CPU empilha 4 na coluna 1; o humano alterna colunas 0 e 2.
Future<void> _cpuWins(GameController controller) async {
  for (final col in [0, 2, 0, 2]) {
    await controller.playHuman(col);
  }
}

void main() {
  test('começa em 0 × 0 sem dados salvos', () async {
    final (controller, _) = await _build();

    expect(controller.score, const Score());
  });

  test('carrega o placar salvo ao criar o controller', () async {
    final (controller, _) = await _build({
      'score.humanWins': 3,
      'score.cpuWins': 2,
      'score.draws': 1,
    });

    expect(controller.score, const Score(humanWins: 3, cpuWins: 2, draws: 1));
  });

  test('vitória do humano soma 1 e persiste', () async {
    final (controller, prefs) = await _build();

    await _humanWins(controller);
    await pumpEventQueue();

    expect(controller.score, const Score(humanWins: 1));
    expect(ScoreRepository(prefs).load(), const Score(humanWins: 1));
  });

  test('vitória da CPU soma 1 e persiste', () async {
    final (controller, prefs) = await _build();

    await _cpuWins(controller);
    await pumpEventQueue();

    expect(controller.score, const Score(cpuWins: 1));
    expect(ScoreRepository(prefs).load(), const Score(cpuWins: 1));
  });

  test('fim de partida não incrementa duas vezes', () async {
    final (controller, _) = await _build();
    var gameOverCalls = 0;
    controller.onGameOver = (_) => gameOverCalls++;

    await _humanWins(controller);
    // Jogada depois do fim é ignorada.
    await controller.playHuman(3);

    expect(gameOverCalls, 1);
    expect(controller.score.humanWins, 1);
  });

  test('nova partida mantém o placar', () async {
    final (controller, _) = await _build();

    await _humanWins(controller);
    controller.newGame();

    expect(controller.score, const Score(humanWins: 1));
  });

  test('resetScore zera o placar e o armazenamento', () async {
    final (controller, prefs) = await _build({
      'score.humanWins': 3,
      'score.cpuWins': 2,
      'score.draws': 1,
    });

    await controller.resetScore();

    expect(controller.score, const Score());
    expect(ScoreRepository(prefs).load(), const Score());
  });
}
