import 'package:material_ui/material_ui.dart';

import '../core/player.dart';

/// Cores do app num só lugar. O tema ([buildTheme]) parte delas.
///
/// Contrastes (WCAG 2.1) conferidos para o critério AA:
/// - borda da ficha vermelha × tabuleiro: 3,6:1; azul × tabuleiro: 4,8:1
///   (elementos gráficos pedem ≥ 3:1 — a cor cheia da ficha sozinha dá só
///   2,0–2,3:1, por isso a borda);
/// - contorno do tabuleiro × tabuleiro: 8,8:1;
/// - texto branco × fundo escuro: 16:1; texto escuro × fundo claro: 12,4:1.
class AppColors {
  AppColors._();

  /// Fundo do modo escuro (e cor dos furos/contornos).
  static const Color background = Color(0xFF14213D);

  /// Fundo do modo claro.
  static const Color backgroundLight = Color(0xFFDCE3EE);

  /// Texto secundário no modo claro (6,9:1 sobre [backgroundLight]).
  static const Color mutedLight = Color(0xFF3A4A66);

  static const Color board = Color(0xFFF2B705);
  static const Color boardOutline = Color(0xFF14213D);
  static const Color hole = Color(0xFF14213D);
  static const Color human = Color(0xFFE53935);
  static const Color cpu = Color(0xFF1E88E5);
  static const Color humanRim = Color(0xFFB71C1C);
  static const Color cpuRim = Color(0xFF0D47A1);
  static const Color highlight = Color(0x33FFFFFF);

  static Color forPlayer(Player player) {
    return switch (player) {
      Player.human => human,
      Player.cpu => cpu,
    };
  }

  static Color rimForPlayer(Player player) {
    return switch (player) {
      Player.human => humanRim,
      Player.cpu => cpuRim,
    };
  }
}
