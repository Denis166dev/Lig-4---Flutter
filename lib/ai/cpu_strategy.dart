import '../core/board.dart';

/// Estratégia da CPU: escolhe a coluna da próxima jogada.
/// Recebe uma cópia do tabuleiro, então pode simular jogadas à vontade.
abstract interface class CpuStrategy {
  int chooseColumn(Board board);
}
