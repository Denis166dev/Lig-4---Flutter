import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/game_state.dart';
import 'package:lig4/core/player.dart';
import 'package:lig4/core/win_checker.dart';

/// Monta um tabuleiro a partir de texto: 'X' = humano, 'O' = CPU, '.' = vazio.
/// Informe só as linhas de baixo (de cima para baixo); o resto fica vazio.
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

Cell cell(int row, int col) => (row: row, col: col);

/// Tabuleiro cheio (42 casas) sem nenhuma linha de 4.
const drawRows = [
  'XOXOXOX',
  'XOXOXOX',
  'OXOXOXO',
  'OXOXOXO',
  'XOXOXOX',
  'XOXOXOX',
];

void main() {
  group('Horizontal', () {
    test('no meio do tabuleiro', () {
      final board = buildBoard(['.XXXX..']);

      expect(
        WinChecker.winningLine(board, 5, 2),
        unorderedEquals([cell(5, 1), cell(5, 2), cell(5, 3), cell(5, 4)]),
      );
      expect(WinChecker.evaluate(board, 5, 2), GameStatus.humanWon);
    });

    test('encostada na borda esquerda (colunas 0 a 3)', () {
      final board = buildBoard(['XXXX...']);

      expect(
        WinChecker.winningLine(board, 5, 0),
        unorderedEquals([cell(5, 0), cell(5, 1), cell(5, 2), cell(5, 3)]),
      );
    });

    test('encostada na borda direita (colunas 3 a 6)', () {
      final board = buildBoard(['...XXXX']);

      expect(
        WinChecker.winningLine(board, 5, 6),
        unorderedEquals([cell(5, 3), cell(5, 4), cell(5, 5), cell(5, 6)]),
      );
    });
  });

  group('Vertical', () {
    test('na base da coluna', () {
      final board = buildBoard(['X......', 'X......', 'X......', 'X......']);

      expect(
        WinChecker.winningLine(board, 2, 0),
        unorderedEquals([cell(2, 0), cell(3, 0), cell(4, 0), cell(5, 0)]),
      );
    });

    test('no topo da coluna', () {
      final board = buildBoard([
        'X......',
        'X......',
        'X......',
        'X......',
        'O......',
        'O......',
      ]);

      expect(
        WinChecker.winningLine(board, 0, 0),
        unorderedEquals([cell(0, 0), cell(1, 0), cell(2, 0), cell(3, 0)]),
      );
    });
  });

  group('Diagonal', () {
    test('descendo para a direita, tocando o canto esquerdo', () {
      final board = buildBoard(['X......', 'OX.....', 'OOX....', 'OOOX...']);

      expect(
        WinChecker.winningLine(board, 2, 0),
        unorderedEquals([cell(2, 0), cell(3, 1), cell(4, 2), cell(5, 3)]),
      );
      expect(WinChecker.evaluate(board, 2, 0), GameStatus.humanWon);
    });

    test('subindo para a direita, tocando o canto direito', () {
      final board = buildBoard(['......X', '.....XO', '....XOO', '...XOOO']);

      expect(
        WinChecker.winningLine(board, 2, 6),
        unorderedEquals([cell(2, 6), cell(3, 5), cell(4, 4), cell(5, 3)]),
      );
    });
  });

  group('Última ficha e sequências', () {
    test('vitória quando a última ficha entra no meio da sequência', () {
      // X X _ X -> a ficha da coluna 2 completa XXXX.
      final board = buildBoard(['XXXX...']);

      expect(WinChecker.evaluate(board, 5, 2), GameStatus.humanWon);
    });

    test('com mais de 4 em linha retorna 4 casas que incluem a última', () {
      final board = buildBoard(['.XXXXX.']);
      final line = WinChecker.winningLine(board, 5, 3);

      expect(line, isNotNull);
      expect(line, hasLength(4));
      expect(line, contains(cell(5, 3)));
    });

    test('3 em linha não é vitória', () {
      final board = buildBoard(['XXX....']);

      expect(WinChecker.winningLine(board, 5, 2), isNull);
      expect(WinChecker.evaluate(board, 5, 2), GameStatus.playing);
    });

    test('fichas de cores diferentes não somam', () {
      final board = buildBoard(['XXOXX..']);

      expect(WinChecker.winningLine(board, 5, 4), isNull);
      expect(WinChecker.evaluate(board, 5, 4), GameStatus.playing);
    });

    test('vitória da CPU retorna cpuWon', () {
      final board = buildBoard(['OOOO...']);

      expect(WinChecker.evaluate(board, 5, 3), GameStatus.cpuWon);
    });
  });

  group('Empate', () {
    test('tabuleiro cheio sem vencedor é draw', () {
      final board = buildBoard(drawRows);

      expect(board.isFull(), isTrue);
      expect(WinChecker.evaluate(board, 0, 6), GameStatus.draw);
    });

    test('vitória na 42ª jogada é vitória, não empate', () {
      final board = buildBoard(['XXXXOXO', ...drawRows.sublist(1)]);

      expect(board.isFull(), isTrue);
      expect(WinChecker.evaluate(board, 0, 3), GameStatus.humanWon);
    });
  });
}
