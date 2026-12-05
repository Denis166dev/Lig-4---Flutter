import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controller/game_controller.dart';
import '../core/game_state.dart';
import 'colors.dart';
import 'widgets/board_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Provisório: o placar (#9) e o indicador de turno (#7) entram aqui.
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _statusText(controller),
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  TextButton(
                    onPressed: controller.newGame,
                    child: const Text('Novo jogo'),
                  ),
                ],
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
          ],
        ),
      ),
    );
  }

  String _statusText(GameController c) {
    return switch (c.status) {
      GameStatus.humanWon => 'Você venceu!',
      GameStatus.cpuWon => 'A CPU venceu',
      GameStatus.draw => 'Empate',
      GameStatus.playing => c.isCpuThinking ? 'CPU pensando...' : 'Sua vez',
    };
  }
}
