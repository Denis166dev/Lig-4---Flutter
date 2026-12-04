import 'dart:math';

import '../core/board.dart';
import 'cpu_strategy.dart';

/// CPU provisória: joga numa coluna válida aleatória.
/// Será substituída pela IA da issue #4.
class RandomCpu implements CpuStrategy {
  RandomCpu([Random? random]) : _random = random ?? Random();

  final Random _random;

  @override
  int chooseColumn(Board board) {
    final columns = board.validColumns();
    return columns[_random.nextInt(columns.length)];
  }
}
