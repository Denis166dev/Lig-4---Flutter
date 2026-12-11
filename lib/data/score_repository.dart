import 'package:shared_preferences/shared_preferences.dart';

import '../core/game_state.dart';

/// Placar acumulado: vitórias do humano, vitórias da CPU e empates.
class Score {
  const Score({this.humanWins = 0, this.cpuWins = 0, this.draws = 0});

  final int humanWins;
  final int cpuWins;
  final int draws;

  /// Devolve um novo placar com o resultado somado.
  /// Partida em andamento não altera nada.
  Score registerResult(GameStatus result) {
    return switch (result) {
      GameStatus.humanWon => Score(
        humanWins: humanWins + 1,
        cpuWins: cpuWins,
        draws: draws,
      ),
      GameStatus.cpuWon => Score(
        humanWins: humanWins,
        cpuWins: cpuWins + 1,
        draws: draws,
      ),
      GameStatus.draw => Score(
        humanWins: humanWins,
        cpuWins: cpuWins,
        draws: draws + 1,
      ),
      GameStatus.playing => this,
    };
  }

  @override
  bool operator ==(Object other) {
    return other is Score &&
        other.humanWins == humanWins &&
        other.cpuWins == cpuWins &&
        other.draws == draws;
  }

  @override
  int get hashCode => Object.hash(humanWins, cpuWins, draws);

  @override
  String toString() => 'Score($humanWins x $cpuWins, empates: $draws)';
}

/// Guarda o placar no SharedPreferences para sobreviver ao fechar o app.
class ScoreRepository {
  ScoreRepository(this._prefs);

  static const humanWinsKey = 'score.humanWins';
  static const cpuWinsKey = 'score.cpuWins';
  static const drawsKey = 'score.draws';

  final SharedPreferences _prefs;

  /// Sem dados salvos, devolve 0 × 0 e 0 empates.
  Score load() {
    return Score(
      humanWins: _prefs.getInt(humanWinsKey) ?? 0,
      cpuWins: _prefs.getInt(cpuWinsKey) ?? 0,
      draws: _prefs.getInt(drawsKey) ?? 0,
    );
  }

  Future<void> save(Score score) async {
    await Future.wait([
      _prefs.setInt(humanWinsKey, score.humanWins),
      _prefs.setInt(cpuWinsKey, score.cpuWins),
      _prefs.setInt(drawsKey, score.draws),
    ]);
  }

  Future<void> reset() async {
    await Future.wait([
      _prefs.remove(humanWinsKey),
      _prefs.remove(cpuWinsKey),
      _prefs.remove(drawsKey),
    ]);
  }
}
