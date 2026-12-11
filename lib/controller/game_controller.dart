import 'dart:async';

import 'package:flutter/foundation.dart';

import '../ai/cpu_player.dart';
import '../core/board.dart';
import '../core/game_state.dart';
import '../core/player.dart';
import '../core/win_checker.dart';
import '../data/score_repository.dart';

/// Orquestra a partida: vez de cada jogador, jogadas, CPU e fim de jogo.
class GameController extends ChangeNotifier {
  GameController({
    required this._cpu,
    this._cpuDelay = const Duration(milliseconds: 500),
    this._runCpuInIsolate = true,
    this._scoreRepository,
  });

  final CpuStrategy _cpu;
  final Duration _cpuDelay;

  /// Se verdadeiro, a CPU calcula fora da thread de UI (compute/isolate).
  final bool _runCpuInIsolate;

  /// Quando nulo, o placar vale só enquanto o app está aberto.
  final ScoreRepository? _scoreRepository;

  late Score _score = _scoreRepository?.load() ?? const Score();

  Board _board = Board();
  Player _currentPlayer = Player.human;
  GameStatus _status = GameStatus.playing;
  List<Cell> _winningCells = const [];
  bool _isCpuThinking = false;
  Cell? _lastMove;

  /// Conta as partidas: se mudar durante a espera da CPU, a jogada
  /// pendente é descartada.
  int _generation = 0;
  bool _disposed = false;

  /// Chamado uma única vez quando a partida termina.
  void Function(GameStatus result)? onGameOver;

  Board get board => _board;
  Player get currentPlayer => _currentPlayer;
  GameStatus get status => _status;

  /// Vazio enquanto não houver vencedor.
  List<Cell> get winningCells => _winningCells;
  bool get isCpuThinking => _isCpuThinking;

  /// Última jogada, usada na animação de queda.
  Cell? get lastMove => _lastMove;

  /// Placar acumulado (persistido quando há repositório).
  Score get score => _score;

  /// Vez do humano, jogo rodando, CPU parada e coluna livre.
  bool canPlay(int col) {
    return _status == GameStatus.playing &&
        !_isCpuThinking &&
        _currentPlayer == Player.human &&
        _board.canDrop(col);
  }

  Future<void> playHuman(int col) async {
    if (!canPlay(col)) return;
    final generation = _generation;

    final humanRow = _board.drop(col, Player.human);
    _lastMove = (row: humanRow, col: col);
    if (_finishIfOver(humanRow, col)) return;

    _currentPlayer = Player.cpu;
    _isCpuThinking = true;
    notifyListeners();

    // O cálculo começa já; a espera garante o tempo mínimo de "pensando".
    final choice = _chooseCpuColumn(_board.copy());
    await Future<void>.delayed(_cpuDelay);
    final cpuCol = await choice;
    if (_disposed || generation != _generation) return;

    final cpuRow = _board.drop(cpuCol, Player.cpu);
    _lastMove = (row: cpuRow, col: cpuCol);
    _isCpuThinking = false;
    if (_finishIfOver(cpuRow, cpuCol)) return;

    _currentPlayer = Player.human;
    notifyListeners();
  }

  /// Limpa o tabuleiro e devolve a vez ao humano.
  /// Se a CPU estiver pensando, a jogada dela é descartada.
  /// O placar não é alterado.
  void newGame() {
    _generation++;
    _board = Board();
    _currentPlayer = Player.human;
    _status = GameStatus.playing;
    _winningCells = const [];
    _isCpuThinking = false;
    _lastMove = null;
    notifyListeners();
  }

  /// Volta o placar para 0 × 0 (e 0 empates), inclusive no armazenamento.
  Future<void> resetScore() async {
    _score = const Score();
    notifyListeners();
    await _scoreRepository?.reset();
  }

  Future<int> _chooseCpuColumn(Board snapshot) {
    if (!_runCpuInIsolate) {
      return Future.value(_cpu.chooseColumn(snapshot));
    }
    return compute(_chooseColumnTask, _CpuRequest(_cpu, snapshot));
  }

  /// Avalia a jogada. Se a partida acabou, atualiza o estado e o placar,
  /// avisa a UI e chama [onGameOver] uma única vez.
  bool _finishIfOver(int row, int col) {
    final result = WinChecker.evaluate(_board, row, col);
    if (result == GameStatus.playing) return false;

    _status = result;
    _winningCells = WinChecker.winningLine(_board, row, col) ?? const [];
    _isCpuThinking = false;
    _registerResult(result);
    notifyListeners();
    onGameOver?.call(result);
    return true;
  }

  /// Soma o resultado ao placar e salva sem travar a UI.
  void _registerResult(GameStatus result) {
    _score = _score.registerResult(result);
    unawaited(
      _scoreRepository
          ?.save(_score)
          .catchError((Object e) => debugPrint('Falha ao salvar placar: $e')),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Dados enviados ao isolate: só a estratégia e uma cópia do tabuleiro.
class _CpuRequest {
  const _CpuRequest(this.cpu, this.board);

  final CpuStrategy cpu;
  final Board board;
}

/// Função de nível superior, como o compute() exige.
int _chooseColumnTask(_CpuRequest request) {
  return request.cpu.chooseColumn(request.board);
}
