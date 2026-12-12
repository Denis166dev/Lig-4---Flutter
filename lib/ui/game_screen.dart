import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controller/game_controller.dart';
import '../core/game_state.dart';
import 'theme.dart';
import 'widgets/board_widget.dart';
import 'widgets/scoreboard_widget.dart';
import 'widgets/turn_indicator.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  /// Espera a animação de queda terminar antes de anunciar o resultado.
  static const Duration announceDelay = Duration(milliseconds: 600);

  late final GameController _controller;
  Timer? _announceTimer;

  @override
  void initState() {
    super.initState();
    _controller = context.read<GameController>();
    _controller.onGameOver = _scheduleAnnouncement;
    _controller.addListener(_cancelIfRestarted);
  }

  @override
  void dispose() {
    _announceTimer?.cancel();
    _controller.removeListener(_cancelIfRestarted);
    _controller.onGameOver = null;
    super.dispose();
  }

  void _scheduleAnnouncement(GameStatus result) {
    _announceTimer?.cancel();
    _announceTimer = Timer(announceDelay, () {
      if (!mounted || _controller.status != result) return;
      _showResultDialog(result);
    });
  }

  /// Se uma nova partida começar durante a espera, não anuncia nada.
  void _cancelIfRestarted() {
    if (_controller.status == GameStatus.playing) {
      _announceTimer?.cancel();
    }
  }

  void _showResultDialog(GameStatus result) {
    final title = switch (result) {
      GameStatus.humanWon => 'Você venceu! 🎉',
      GameStatus.cpuWon => 'A CPU venceu!',
      GameStatus.draw => 'Empate!',
      GameStatus.playing => '',
    };

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('result-dialog'),
        title: Text(title),
        content: const Text('Quer jogar outra partida?'),
        actions: [
          // Fechar deixa o usuário ver o tabuleiro final.
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Fechar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _controller.newGame();
            },
            child: const Text('Nova partida'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = GameColors.of(context);
    final isDark =
        ThemeData.estimateBrightnessForColor(colors.background) ==
        Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ícones da barra de status legíveis sobre o fundo de cada modo.
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: Column(
            children: [
              const ScoreboardWidget(),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [TurnIndicator()],
                ),
              ),
              const Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: BoardWidget(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: FilledButton.icon(
                  key: const ValueKey('new-game-button'),
                  onPressed: _controller.newGame,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Nova partida'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
