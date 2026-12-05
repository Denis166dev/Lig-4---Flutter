import 'package:material_ui/material_ui.dart';

import '../core/player.dart';

/// Cores do app num só lugar, para facilitar o tema (issue #11).
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF14213D);
  static const Color board = Color(0xFFF2B705);
  static const Color hole = Color(0xFF14213D);
  static const Color human = Color(0xFFE53935);
  static const Color cpu = Color(0xFF1E88E5);
  static const Color highlight = Color(0x33FFFFFF);

  static Color forPlayer(Player player) {
    return switch (player) {
      Player.human => human,
      Player.cpu => cpu,
    };
  }
}
