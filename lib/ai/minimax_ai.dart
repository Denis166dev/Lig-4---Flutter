import '../core/board.dart';
import '../core/player.dart';
import 'cpu_player.dart';

const int _emptyCell = 0;
const int _cpuCell = 1;
const int _humanCell = 2;

/// Direções: horizontal, vertical, diagonal ↘ e diagonal ↗.
const List<(int, int)> _directions = [(0, 1), (1, 0), (1, 1), (-1, 1)];

/// CPU difícil: minimax com poda alfa-beta.
///
/// A busca usa uma grade interna de números, com jogar e desfazer, para
/// ser rápida e para não depender de cópias do [Board].
class MinimaxAi implements CpuStrategy {
  MinimaxAi({this.depth = 5}) : assert(depth >= 1, 'depth deve ser >= 1');

  /// Quantas jogadas à frente a busca enxerga.
  final int depth;

  static const int _winScore = 1000000;
  static const int _infinity = 1 << 30;

  /// Do centro para as bordas: melhora a poda e desempata pelo centro.
  static const List<int> _preferredOrder = [3, 2, 4, 1, 5, 0, 6];

  /// Todas as janelas de 4 casas (índices de 0 a 41), calculadas uma vez.
  static final List<List<int>> _windows = _buildWindows();

  static List<List<int>> _buildWindows() {
    final windows = <List<int>>[];
    for (var row = 0; row < Board.rows; row++) {
      for (var col = 0; col < Board.cols; col++) {
        for (final (dRow, dCol) in _directions) {
          final endRow = row + 3 * dRow;
          final endCol = col + 3 * dCol;
          if (endRow < 0 ||
              endRow >= Board.rows ||
              endCol < 0 ||
              endCol >= Board.cols) {
            continue;
          }
          windows.add([
            for (var i = 0; i < 4; i++)
              (row + i * dRow) * Board.cols + (col + i * dCol),
          ]);
        }
      }
    }
    return windows;
  }

  @override
  int chooseColumn(Board board) {
    final grid = _Grid.from(board);

    var bestCol = -1;
    var bestScore = -_infinity;
    var alpha = -_infinity;

    for (final col in _preferredOrder) {
      if (!grid.canDrop(col)) continue;

      final row = grid.drop(col, _cpuCell);
      final score = _minimax(
        grid,
        depth - 1,
        1,
        alpha,
        _infinity,
        false,
        row,
        col,
      );
      grid.undo(col);

      // ">" estrito: em empate, vale a coluna mais próxima do centro.
      if (bestCol == -1 || score > bestScore) {
        bestScore = score;
        bestCol = col;
      }
      if (bestScore > alpha) alpha = bestScore;
    }

    if (bestCol == -1) {
      throw StateError('Tabuleiro cheio: não há jogada possível');
    }
    return bestCol;
  }

  /// [maximizing] = é a vez da CPU. A última jogada foi do outro jogador.
  int _minimax(
    _Grid grid,
    int depthLeft,
    int ply,
    int alpha,
    int beta,
    bool maximizing,
    int lastRow,
    int lastCol,
  ) {
    final lastPlayer = maximizing ? _humanCell : _cpuCell;
    if (grid.wins(lastRow, lastCol, lastPlayer)) {
      // Quanto mais cedo a vitória, melhor (e a derrota, pior).
      return lastPlayer == _cpuCell ? _winScore - ply : -_winScore + ply;
    }
    if (grid.isFull) return 0;
    if (depthLeft == 0) return _evaluate(grid);

    if (maximizing) {
      var best = -_infinity;
      for (final col in _preferredOrder) {
        if (!grid.canDrop(col)) continue;
        final row = grid.drop(col, _cpuCell);
        final score = _minimax(
          grid,
          depthLeft - 1,
          ply + 1,
          alpha,
          beta,
          false,
          row,
          col,
        );
        grid.undo(col);
        if (score > best) best = score;
        if (best > alpha) alpha = best;
        if (alpha >= beta) break;
      }
      return best;
    }

    var best = _infinity;
    for (final col in _preferredOrder) {
      if (!grid.canDrop(col)) continue;
      final row = grid.drop(col, _humanCell);
      final score = _minimax(
        grid,
        depthLeft - 1,
        ply + 1,
        alpha,
        beta,
        true,
        row,
        col,
      );
      grid.undo(col);
      if (score < best) best = score;
      if (best < beta) beta = best;
      if (alpha >= beta) break;
    }
    return best;
  }

  /// Pontuação da posição, do ponto de vista da CPU.
  int _evaluate(_Grid grid) {
    var score = 0;

    for (final window in _windows) {
      var cpu = 0;
      var human = 0;
      for (final index in window) {
        final cell = grid.cells[index];
        if (cell == _cpuCell) {
          cpu++;
        } else if (cell == _humanCell) {
          human++;
        }
      }
      final empty = 4 - cpu - human;

      if (cpu == 3 && empty == 1) {
        score += 5;
      } else if (cpu == 2 && empty == 2) {
        score += 2;
      } else if (human == 3 && empty == 1) {
        score -= 4;
      }
    }

    const centerCol = Board.cols ~/ 2;
    for (var row = 0; row < Board.rows; row++) {
      if (grid.cells[row * Board.cols + centerCol] == _cpuCell) score += 3;
    }
    return score;
  }
}

/// Grade de trabalho da busca: números simples, com jogar e desfazer.
class _Grid {
  _Grid(this.cells, this.heights, this.moves);

  factory _Grid.from(Board board) {
    final cells = List<int>.filled(Board.rows * Board.cols, _emptyCell);
    final heights = List<int>.filled(Board.cols, 0);
    var moves = 0;

    for (var row = 0; row < Board.rows; row++) {
      for (var col = 0; col < Board.cols; col++) {
        final player = board.cellAt(row, col);
        if (player == null) continue;
        cells[row * Board.cols + col] = player == Player.cpu
            ? _cpuCell
            : _humanCell;
        heights[col]++;
        moves++;
      }
    }
    return _Grid(cells, heights, moves);
  }

  final List<int> cells;

  /// Quantas fichas há em cada coluna.
  final List<int> heights;
  int moves;

  bool get isFull => moves == Board.rows * Board.cols;

  bool canDrop(int col) => heights[col] < Board.rows;

  /// Solta a ficha e retorna a linha onde ela parou.
  int drop(int col, int who) {
    final row = Board.rows - 1 - heights[col];
    cells[row * Board.cols + col] = who;
    heights[col]++;
    moves++;
    return row;
  }

  /// Desfaz a última ficha da coluna.
  void undo(int col) {
    heights[col]--;
    final row = Board.rows - 1 - heights[col];
    cells[row * Board.cols + col] = _emptyCell;
    moves--;
  }

  /// A ficha em (row, col) completa 4 ou mais do jogador [who]?
  bool wins(int row, int col, int who) {
    for (final (dRow, dCol) in _directions) {
      final total =
          1 +
          _run(row, col, dRow, dCol, who) +
          _run(row, col, -dRow, -dCol, who);
      if (total >= 4) return true;
    }
    return false;
  }

  int _run(int row, int col, int dRow, int dCol, int who) {
    var count = 0;
    var r = row + dRow;
    var c = col + dCol;
    while (r >= 0 &&
        r < Board.rows &&
        c >= 0 &&
        c < Board.cols &&
        cells[r * Board.cols + c] == who) {
      count++;
      r += dRow;
      c += dCol;
    }
    return count;
  }
}
