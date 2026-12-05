import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controller/game_controller.dart';
import 'colors.dart';
import 'widgets/board_widget.dart';
import 'widgets/turn_indicator.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<GameController>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Provisório: o placar (#9) entra aqui junto do indicador.
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const TurnIndicator(),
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
}
