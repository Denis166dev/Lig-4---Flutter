import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// Cores da tela de jogo que mudam entre o modo claro e o escuro.
@immutable
class GameColors extends ThemeExtension<GameColors> {
  const GameColors({
    required this.background,
    required this.onBackground,
    required this.onBackgroundMuted,
  });

  final Color background;
  final Color onBackground;
  final Color onBackgroundMuted;

  static const dark = GameColors(
    background: AppColors.background,
    onBackground: Colors.white,
    onBackgroundMuted: Colors.white70,
  );

  static const light = GameColors(
    background: AppColors.backgroundLight,
    onBackground: AppColors.background,
    onBackgroundMuted: AppColors.mutedLight,
  );

  /// Cores do tema atual; sem a extensão (ex.: em testes), usa o modo escuro.
  static GameColors of(BuildContext context) {
    return Theme.of(context).extension<GameColors>() ?? dark;
  }

  @override
  GameColors copyWith({
    Color? background,
    Color? onBackground,
    Color? onBackgroundMuted,
  }) {
    return GameColors(
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      onBackgroundMuted: onBackgroundMuted ?? this.onBackgroundMuted,
    );
  }

  @override
  GameColors lerp(GameColors? other, double t) {
    if (other == null) return this;
    return GameColors(
      background: Color.lerp(background, other.background, t)!,
      onBackground: Color.lerp(onBackground, other.onBackground, t)!,
      onBackgroundMuted: Color.lerp(
        onBackgroundMuted,
        other.onBackgroundMuted,
        t,
      )!,
    );
  }
}

/// Tema do app a partir da cor do tabuleiro, no modo claro ou escuro.
ThemeData buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final gameColors = isDark ? GameColors.dark : GameColors.light;

  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.board,
      brightness: brightness,
    ),
    scaffoldBackgroundColor: gameColors.background,
    extensions: [gameColors],
  );
}
