/// Jogadores da partida. A cor fica na UI; aqui só existe a identidade.
enum Player {
  /// Vermelho, sempre começa.
  human,

  /// Azul.
  cpu;

  Player get opponent => this == human ? cpu : human;
}
