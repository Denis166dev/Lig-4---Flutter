import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/ai/heuristic_ai.dart';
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

/// Coluna 3 cheia, alternando as cores, sem ameaça nenhuma.
const centerFullRows = [
  '...X...',
  '...O...',
  '...X...',
  '...O...',
  '...X...',
  '...O...',
];

void main() {
  test('com 3 azuis em linha e a 4ª casa livre, completa e vence', () {
    final board = buildBoard(['.....O.', '.....O.', '.....O.']);

    expect(HeuristicAI().chooseColumn(board), 5);
  });

  test('com 3 vermelhas em linha, bloqueia', () {
    final board = buildBoard(['.X.....', '.X.....', '.X.....']);

    expect(HeuristicAI().chooseColumn(board), 1);
  });

  test('podendo vencer e bloquear, prefere vencer', () {
    final board = buildBoard(['.X...O.', '.X...O.', '.X...O.']);

    expect(HeuristicAI().chooseColumn(board), 5);
  });

  test('tabuleiro vazio, joga na coluna 3', () {
    expect(HeuristicAI().chooseColumn(Board()), 3);
  });

  test('centro cheio, escolhe a próxima da ordem de preferência', () {
    final board = buildBoard(centerFullRows);

    expect(board.canDrop(3), isFalse);
    expect(HeuristicAI().chooseColumn(board), 2);
  });

  test('não joga onde entrega a vitória ao humano na casa de cima', () {
    // Se a CPU jogar na coluna 3, o humano completa X X X X na linha 4.
    final board = buildBoard(['.XX.X..', '.XO.X..']);

    expect(HeuristicAI().chooseColumn(board), 2);
  });

  test('nunca retorna coluna cheia (tabuleiro quase cheio)', () {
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
    expect(HeuristicAI().chooseColumn(board), 4);
    expect(HeuristicAI(Random(1)).chooseColumn(board), 4);
  });

  test('com Random, desempata entre colunas equidistantes do centro', () {
    final board = buildBoard(centerFullRows);

    expect(HeuristicAI(Random(42)).chooseColumn(board), isIn([2, 4]));
  });
}
