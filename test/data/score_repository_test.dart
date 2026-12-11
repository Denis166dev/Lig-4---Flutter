import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lig4/core/game_state.dart';
import 'package:lig4/data/score_repository.dart';

Future<SharedPreferences> _prefs([Map<String, Object> initial = const {}]) {
  SharedPreferences.setMockInitialValues(initial);
  return SharedPreferences.getInstance();
}

void main() {
  test('sem dados salvos devolve 0 × 0 e 0 empates', () async {
    final repo = ScoreRepository(await _prefs());

    expect(repo.load(), const Score());
  });

  test('salvar e carregar devolve os mesmos valores', () async {
    final prefs = await _prefs();
    await ScoreRepository(prefs)
        .save(const Score(humanWins: 3, cpuWins: 2, draws: 1));

    // Outra instância sobre o mesmo armazenamento: simula reabrir o app.
    final reopened = ScoreRepository(prefs);
    expect(reopened.load(), const Score(humanWins: 3, cpuWins: 2, draws: 1));
  });

  test('usa as chaves definidas na issue', () async {
    final prefs = await _prefs();
    await ScoreRepository(prefs)
        .save(const Score(humanWins: 3, cpuWins: 2, draws: 1));

    expect(prefs.getInt('score.humanWins'), 3);
    expect(prefs.getInt('score.cpuWins'), 2);
    expect(prefs.getInt('score.draws'), 1);
  });

  test('vitória, derrota e empate incrementam o contador certo', () {
    const start = Score(humanWins: 1, cpuWins: 1, draws: 1);

    expect(
      start.registerResult(GameStatus.humanWon),
      const Score(humanWins: 2, cpuWins: 1, draws: 1),
    );
    expect(
      start.registerResult(GameStatus.cpuWon),
      const Score(humanWins: 1, cpuWins: 2, draws: 1),
    );
    expect(
      start.registerResult(GameStatus.draw),
      const Score(humanWins: 1, cpuWins: 1, draws: 2),
    );
  });

  test('partida em andamento não altera o placar', () {
    const start = Score(humanWins: 1, cpuWins: 2, draws: 3);

    expect(start.registerResult(GameStatus.playing), start);
  });

  test('zerar volta tudo a 0', () async {
    final repo = ScoreRepository(await _prefs());
    await repo.save(const Score(humanWins: 5, cpuWins: 4, draws: 3));

    await repo.reset();

    expect(repo.load(), const Score());
  });
}
