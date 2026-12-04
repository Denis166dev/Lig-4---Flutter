import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/ai/minimax_ai.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/player.dart';

/// Monta um tabuleiro a partir de texto: 'X' = humano, 'O' = CPU,
/// '.' = vazio. Informe só as linhas de baixo (de cima para baixo).
Board buildBoard(List<String> lowerRows) {
  final rows = [
    for (var i = 0; i < Board.rows - lowerRows.length; i++) '.......',
    ...lowerRows,
  ];
  final board = Board();
  for (var col = 0; col < Board.cols; col++) {
    for (var row = Board.rows - 1; row >= 0; row--) {
      final symbol = rows[row][col];
      if (symbol == '.') break;
      board.drop(col, symbol == 'X' ? Player.human : Player.cpu);
    }
  }
  return board;
}

void main() {
  test('escolhe vitória imediata', () {
    final board = buildBoard(['.....O.', '.....O.', '.....O.']);

    expect(MinimaxAi().chooseColumn(board), 5);
  });

  test('bloqueia vitória imediata do humano', () {
    final board = buildBoard(['.X.....', '.X.....', '.X.....']);

    expect(MinimaxAi().chooseColumn(board), 1);
  });

  test('podendo vencer e bloquear, prefere vencer', () {
    final board = buildBoard(['.X...O.', '.X...O.', '.X...O.']);

    expect(MinimaxAi().chooseColumn(board), 5);
  });

  test('detecta ameaça dupla em 2 jogadas', () {
    // Se o humano jogar na coluna 1 ou 4 sem resposta, ele fica com duas
    // colunas para vencer. Só jogar nessas colunas evita a derrota.
    final board = buildBoard(['..XX...']);

    expect(MinimaxAi().chooseColumn(board), isIn([1, 4]));
  });

  test('nunca retorna coluna cheia', () {
    // Só a coluna 4 ainda aceita ficha.
    final board = buildBoard([
      'XOXO.OX',
      'XOXOXOX',
      'OXOXOXO',
      'OXOXOXO',
      'XOXOXOX',
      'XOXOXOX',
    ]);

    expect(board.validColumns(), [4]);
    expect(MinimaxAi().chooseColumn(board), 4);
  });

  test('profundidade 1 no tabuleiro vazio joga no centro', () {
    expect(MinimaxAi(depth: 1).chooseColumn(Board()), 3);
  });

  test('tempo de resposta < 1 s com profundidade 5 no tabuleiro vazio', () {
    final board = Board();
    final watch = Stopwatch()..start();

    final col = MinimaxAi().chooseColumn(board);

    watch.stop();
    expect(board.canDrop(col), isTrue);
    expect(watch.elapsedMilliseconds, lessThan(1000));
  });
}
