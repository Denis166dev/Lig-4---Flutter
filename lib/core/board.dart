import 'player.dart';

/// Tabuleiro 7x6. A linha 0 é o topo e a linha 5 é a base.
class Board {
  static const int rows = 6;
  static const int cols = 7;

  final List<List<Player?>> _cells;
  int _moveCount;

  Board()
    : _cells = List.generate(rows, (_) => List<Player?>.filled(cols, null)),
      _moveCount = 0;

  Board._(this._cells, this._moveCount);

  /// Retorna quem ocupa a casa, ou null se estiver vazia.
  Player? cellAt(int row, int col) {
    if (row < 0 || row >= rows || col < 0 || col >= cols) {
      throw RangeError('Casa ($row, $col) fora do tabuleiro');
    }
    return _cells[row][col];
  }

  /// A coluna existe e ainda não está cheia.
  bool canDrop(int col) {
    if (col < 0 || col >= cols) return false;
    return _cells[0][col] == null;
  }

  /// Solta a ficha na coluna e retorna a linha onde ela parou.
  /// Lança [ArgumentError] se a coluna for inválida ou estiver cheia.
  int drop(int col, Player p) {
    if (!canDrop(col)) {
      throw ArgumentError('Coluna $col inválida ou cheia');
    }
    var row = rows - 1;
    while (_cells[row][col] != null) {
      row--;
    }
    _cells[row][col] = p;
    _moveCount++;
    return row;
  }

  /// Quantas casas vazias restam na coluna (0 = cheia).
  int freeCellsIn(int col) {
    if (col < 0 || col >= cols) {
      throw RangeError('Coluna $col fora do tabuleiro');
    }
    var free = 0;
    while (free < rows && _cells[free][col] == null) {
      free++;
    }
    return free;
  }

  /// Colunas que ainda aceitam ficha.
  List<int> validColumns() => [
    for (var col = 0; col < cols; col++)
      if (canDrop(col)) col,
  ];

  bool isFull() => _moveCount == rows * cols;

  int get moveCount => _moveCount;

  /// Cópia profunda: alterar a cópia não afeta o original.
  Board copy() {
    return Board._([
      for (final row in _cells) List<Player?>.of(row),
    ], _moveCount);
  }
}
