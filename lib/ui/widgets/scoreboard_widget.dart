import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/game_controller.dart';
import '../../core/player.dart';
import '../theme.dart';
import 'disc_widget.dart';

/// Placar fixo no topo: Você (vermelho) X × Y CPU (azul), empates e zerar.
class ScoreboardWidget extends StatelessWidget {
  const ScoreboardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final score = context.watch<GameController>().score;
    final colors = GameColors.of(context);
    final scoreStyle = TextStyle(
      color: colors.onBackground,
      fontSize: 28,
      fontWeight: FontWeight.bold,
    );
    final labelStyle = TextStyle(color: colors.onBackground, fontSize: 16);
    final dot = colors.onBackground;

    return Padding(
      key: const ValueKey('scoreboard'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PlayerToken(player: Player.human, diameter: 22, outline: dot),
              const SizedBox(width: 8),
              Text('Você', style: labelStyle),
              const SizedBox(width: 16),
              Text(
                '${score.humanWins}',
                key: const ValueKey('score-human'),
                style: scoreStyle,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('×', style: scoreStyle),
              ),
              Text(
                '${score.cpuWins}',
                key: const ValueKey('score-cpu'),
                style: scoreStyle,
              ),
              const SizedBox(width: 16),
              Text('CPU', style: labelStyle),
              const SizedBox(width: 8),
              PlayerToken(player: Player.cpu, diameter: 22, outline: dot),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Empates: ${score.draws}',
                key: const ValueKey('score-draws'),
                style: TextStyle(color: colors.onBackgroundMuted, fontSize: 13),
              ),
              const SizedBox(width: 8),
              TextButton(
                key: const ValueKey('reset-score-button'),
                style: TextButton.styleFrom(
                  foregroundColor: colors.onBackgroundMuted,
                ),
                onPressed: () => _confirmReset(context),
                child: const Text('Zerar placar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final controller = context.read<GameController>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('reset-score-dialog'),
        title: const Text('Zerar placar?'),
        content: const Text(
          'As vitórias, derrotas e empates salvos serão apagados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const ValueKey('reset-score-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Zerar'),
          ),
        ],
      ),
    );

    if (confirmed == true) await controller.resetScore();
  }
}
