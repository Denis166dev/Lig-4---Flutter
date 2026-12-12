import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/player.dart';

void main() {
  group('Player', () {
    test('opponent devolve o adversário', () {
      expect(Player.human.opponent, Player.cpu);
      expect(Player.cpu.opponent, Player.human);
    });
  });

  group('Board', () {
    test('tabuleiro novo: 42 casas vazias e colunas 0..6 válidas', () {
      final board = Board();

      for (var row = 0; row < Board.rows; row++) {
        for (var col = 0; col < Board.cols; col++) {
          expect(board.cellAt(row, col), isNull);
        }
      }
      expect(board.validColumns(), [0, 1, 2, 3, 4, 5, 6]);
      expect(board.moveCount, 0);
      expect(board.isFull(), isFalse);
    });

    test('primeira ficha cai na linha 5 e a segunda na linha 4', () {
      final board = Board();

      expect(board.drop(3, Player.human), 5);
      expect(board.drop(3, Player.cpu), 4);
      expect(board.cellAt(5, 3), Player.human);
      expect(board.cellAt(4, 3), Player.cpu);
      expect(board.moveCount, 2);
    });

    test('após 6 fichas a coluna fica cheia e drop lança erro', () {
      final board = Board();
      for (var i = 0; i < Board.rows; i++) {
        board.drop(0, i.isEven ? Player.human : Player.cpu);
      }

      expect(board.canDrop(0), isFalse);
      expect(board.validColumns(), [1, 2, 3, 4, 5, 6]);
      expect(() => board.drop(0, Player.human), throwsArgumentError);
    });

    test('coluna fora do intervalo é rejeitada', () {
      final board = Board();

      expect(board.canDrop(-1), isFalse);
      expect(board.canDrop(7), isFalse);
      expect(() => board.drop(-1, Player.human), throwsArgumentError);
      expect(() => board.drop(7, Player.human), throwsArgumentError);
    });

    test('42 jogadas válidas deixam isFull() verdadeiro', () {
      final board = Board();
      for (var col = 0; col < Board.cols; col++) {
        for (var i = 0; i < Board.rows; i++) {
          board.drop(col, i.isEven ? Player.human : Player.cpu);
        }
      }

      expect(board.moveCount, 42);
      expect(board.isFull(), isTrue);
      expect(board.validColumns(), isEmpty);
    });

    test('alterar a cópia não altera o original', () {
      final original = Board()..drop(2, Player.human);
      final copia = original.copy();

      copia.drop(2, Player.cpu);
      copia.drop(5, Player.human);

      expect(original.moveCount, 1);
      expect(original.cellAt(4, 2), isNull);
      expect(original.cellAt(5, 5), isNull);
      expect(copia.moveCount, 3);
      expect(copia.cellAt(4, 2), Player.cpu);
    });

    test('freeCellsIn conta as casas vazias da coluna', () {
      final board = Board();
      expect(board.freeCellsIn(2), Board.rows);

      board.drop(2, Player.human);
      board.drop(2, Player.cpu);
      expect(board.freeCellsIn(2), Board.rows - 2);
      expect(board.freeCellsIn(3), Board.rows);

      for (var i = 0; i < Board.rows - 2; i++) {
        board.drop(2, Player.human);
      }
      expect(board.freeCellsIn(2), 0);
    });

    test('freeCellsIn rejeita coluna fora do tabuleiro', () {
      final board = Board();
      expect(() => board.freeCellsIn(-1), throwsRangeError);
      expect(() => board.freeCellsIn(Board.cols), throwsRangeError);
    });
  });
}
