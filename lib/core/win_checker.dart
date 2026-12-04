import 'board.dart';
import 'game_state.dart';
import 'player.dart';

/// Posição de uma casa no tabuleiro.
typedef Cell = ({int row, int col});

class WinChecker {
  static const List<Cell> _directions = [
    (row: 0, col: 1), // horizontal
    (row: 1, col: 0), // vertical
    (row: 1, col: 1), // diagonal ↘
    (row: -1, col: 1), // diagonal ↗
  ];

  /// Verifica só as linhas que passam pela última jogada (row, col).
  /// Retorna 4 casas vencedoras que incluem a última jogada,
  /// ou null se não houve vitória.
  static List<Cell>? winningLine(Board b, int row, int col) {
    final player = b.cellAt(row, col);
    if (player == null) return null;

    for (final d in _directions) {
      final backward = _collect(b, player, row, col, -d.row, -d.col);
      final forward = _collect(b, player, row, col, d.row, d.col);

      if (backward.length + 1 + forward.length >= 4) {
        final line = [...backward.reversed, (row: row, col: col), ...forward];
        final start = backward.length >= 3 ? backward.length - 3 : 0;
        return line.sublist(start, start + 4);
      }
    }
    return null;
  }

  /// playing / humanWon / cpuWon / draw
  static GameStatus evaluate(Board b, int lastRow, int lastCol) {
    if (winningLine(b, lastRow, lastCol) != null) {
      return b.cellAt(lastRow, lastCol) == Player.human
          ? GameStatus.humanWon
          : GameStatus.cpuWon;
    }
    return b.isFull() ? GameStatus.draw : GameStatus.playing;
  }

  /// Casas seguidas do mesmo jogador, andando em uma direção a partir
  /// da casa (row, col), sem incluí-la.
  static List<Cell> _collect(
    Board b,
    Player player,
    int row,
    int col,
    int dRow,
    int dCol,
  ) {
    final cells = <Cell>[];
    var r = row + dRow;
    var c = col + dCol;
    while (r >= 0 &&
        r < Board.rows &&
        c >= 0 &&
        c < Board.cols &&
        b.cellAt(r, c) == player) {
      cells.add((row: r, col: c));
      r += dRow;
      c += dCol;
    }
    return cells;
  }
}
