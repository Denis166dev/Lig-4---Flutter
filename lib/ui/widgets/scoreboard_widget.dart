import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/game_controller.dart';
import '../colors.dart';

/// Placar fixo no topo: Você (vermelho) X × Y CPU (azul), empates e zerar.
class ScoreboardWidget extends StatelessWidget {
  const ScoreboardWidget({super.key});

  static const _scoreStyle = TextStyle(
    color: Colors.white,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );
  static const _labelStyle = TextStyle(color: Colors.white, fontSize: 16);

  @override
  Widget build(BuildContext context) {
    final score = context.watch<GameController>().score;

    return Padding(
      key: const ValueKey('scoreboard'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const _PlayerDot(color: AppColors.human),
              const SizedBox(width: 8),
              const Text('Você', style: _labelStyle),
              const SizedBox(width: 16),
              Text(
                '${score.humanWins}',
                key: const ValueKey('score-human'),
                style: _scoreStyle,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('×', style: _scoreStyle),
              ),
              Text(
                '${score.cpuWins}',
                key: const ValueKey('score-cpu'),
                style: _scoreStyle,
              ),
              const SizedBox(width: 16),
              const Text('CPU', style: _labelStyle),
              const SizedBox(width: 8),
              const _PlayerDot(color: AppColors.cpu),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Empates: ${score.draws}',
                key: const ValueKey('score-draws'),
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(width: 8),
              TextButton(
                key: const ValueKey('reset-score-button'),
                style: TextButton.styleFrom(foregroundColor: Colors.white70),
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

class _PlayerDot extends StatelessWidget {
  const _PlayerDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }
}
