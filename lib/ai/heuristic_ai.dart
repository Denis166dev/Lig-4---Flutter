import 'dart:math';

import '../core/board.dart';
import '../core/player.dart';
import '../core/win_checker.dart';
import 'cpu_player.dart';

/// CPU de nível heurístico. Ordem de decisão:
/// 1. vencer, 2. bloquear o humano, 3. não entregar vitória,
/// 4. preferir o centro.
class HeuristicAI implements CpuStrategy {
  /// Sem [random] a escolha é determinística. Com ele, o desempate entre
  /// colunas equidistantes do centro (2 e 4, por exemplo) é aleatório.
  HeuristicAI([this._random]);

  final Random? _random;

  /// Ordem de preferência: do centro para as bordas.
  static const List<int> _preferredOrder = [3, 2, 4, 1, 5, 0, 6];
  static const int _centerCol = 3;

  @override
  int chooseColumn(Board board) {
    final columns = _preferredOrder.where(board.canDrop).toList();
    if (columns.isEmpty) {
      throw StateError('Tabuleiro cheio: não há jogada possível');
    }

    // 1. Vencer.
    for (final col in columns) {
      if (_wins(board, col, Player.cpu)) return col;
    }

    // 2. Bloquear a vitória imediata do humano.
    for (final col in columns) {
      if (_wins(board, col, Player.human)) return col;
    }

    // 3. Evitar entregar a vitória na casa logo acima.
    final safe = columns.where((col) => !_givesHumanWin(board, col)).toList();

    // 4. Centro (se todas entregarem, joga na melhor entre todas).
    return _pick(safe.isEmpty ? columns : safe);
  }

  /// O jogador [player] vence ao soltar uma ficha em [col]?
  bool _wins(Board board, int col, Player player) {
    final test = board.copy();
    final row = test.drop(col, player);
    return WinChecker.winningLine(test, row, col) != null;
  }

  /// Se a CPU jogar em [col], o humano vence logo acima?
  bool _givesHumanWin(Board board, int col) {
    final test = board.copy();
    test.drop(col, Player.cpu);
    if (!test.canDrop(col)) return false;
    return _wins(test, col, Player.human);
  }

  /// Primeira da lista; com [_random], sorteia entre as equidistantes.
  int _pick(List<int> candidates) {
    final random = _random;
    if (random == null) return candidates.first;

    final distance = (candidates.first - _centerCol).abs();
    final ties = candidates
        .where((col) => (col - _centerCol).abs() == distance)
        .toList();
    return ties[random.nextInt(ties.length)];
  }
}
