import 'package:material_ui/material_ui.dart';

import '../../core/player.dart';
import '../colors.dart';

/// Ficha de um jogador. Se [fallDistance] > 0, cai de cima até a posição final.
class DiscWidget extends StatelessWidget {
  const DiscWidget({
    super.key,
    required this.player,
    required this.diameter,
    this.fallDistance = 0,
  });

  final Player player;
  final double diameter;

  /// Distância da queda, em pixels (0 = sem animação).
  final double fallDistance;

  static const Duration fallDuration = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    final disc = PlayerToken(player: player, diameter: diameter);

    if (fallDistance <= 0) return disc;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: -fallDistance, end: 0),
      duration: fallDuration,
      curve: Curves.bounceOut,
      child: disc,
      builder: (context, dy, child) {
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
    );
  }
}

/// Aparência da ficha: cor do jogador, borda mais escura (contraste com o
/// tabuleiro) e um símbolo sutil — pessoa para você, robô para a CPU — para
/// que as fichas não se distingam só pela cor.
class PlayerToken extends StatelessWidget {
  const PlayerToken({
    super.key,
    required this.player,
    required this.diameter,
    this.outline,
  });

  final Player player;
  final double diameter;

  /// Contorno extra por fora da borda (ex.: para destacar do fundo da tela).
  final Color? outline;

  static IconData symbolFor(Player player) {
    return switch (player) {
      Player.human => Icons.person,
      Player.cpu => Icons.smart_toy,
    };
  }

  @override
  Widget build(BuildContext context) {
    final rimWidth = (diameter * 0.08).clamp(1.5, 6.0);

    return ExcludeSemantics(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.forPlayer(player),
          border: Border.all(
            color: outline ?? AppColors.rimForPlayer(player),
            width: outline == null ? rimWidth : 2,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          symbolFor(player),
          size: diameter * 0.5,
          color: Colors.black.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
