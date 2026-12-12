import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/game_controller.dart';
import '../../core/game_state.dart';
import '../../core/player.dart';
import '../colors.dart';
import '../theme.dart';
import 'disc_widget.dart';

/// Mostra de quem é a vez (ou o resultado, quando a partida termina).
class TurnIndicator extends StatelessWidget {
  const TurnIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();
    final colors = GameColors.of(context);

    final (Player? player, String text) = switch (controller.status) {
      GameStatus.humanWon => (Player.human, 'Você venceu!'),
      GameStatus.cpuWon => (Player.cpu, 'A CPU venceu'),
      GameStatus.draw => (null, 'Empate'),
      GameStatus.playing =>
        controller.isCpuThinking
            ? (Player.cpu, 'CPU pensando...')
            : (Player.human, 'Sua vez'),
    };

    final showSpinner =
        controller.status == GameStatus.playing && controller.isCpuThinking;

    return Row(
      key: const ValueKey('turn-indicator'),
      mainAxisSize: MainAxisSize.min,
      children: [
        if (player != null) ...[
          PlayerToken(
            player: player,
            diameter: 26,
            outline: colors.onBackground,
          ),
          const SizedBox(width: 10),
        ],
        Text(text, style: TextStyle(color: colors.onBackground, fontSize: 18)),
        if (showSpinner) ...[
          const SizedBox(width: 10),
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.cpu,
            ),
          ),
        ],
      ],
    );
  }
}
