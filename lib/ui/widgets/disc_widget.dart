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
    final disc = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.forPlayer(player),
      ),
    );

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
