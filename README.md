# Lig 4 — Flutter

[![CI](https://github.com/Denis166dev/Lig-4---Flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/Denis166dev/Lig-4---Flutter/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart)

App mobile do jogo **Lig 4** (Connect Four) feito em **Flutter**, em que um jogador humano enfrenta a CPU.

> 🚧 **Em desenvolvimento.** O andamento está no [board do projeto](https://github.com/users/Denis166dev/projects/2) e nas [issues](https://github.com/Denis166dev/Lig-4---Flutter/issues).

## Como jogar

- O tabuleiro tem **7 colunas × 6 linhas** (42 espaços, 21 fichas por jogador).
- Você joga com as fichas **vermelhas** e a CPU com as **azuis**.
- **Você sempre começa.** Toque em uma coluna e a ficha cai na linha livre mais baixa.
- Os jogadores alternam as jogadas.
- Vence quem alinhar **4 fichas** na horizontal, na vertical ou na diagonal.
- Se os 42 espaços forem preenchidos sem vencedor, a partida termina **empatada**.
- O **placar** conta as vitórias de cada jogador (e os empates) e fica salvo mesmo depois de fechar o app.

## Requisitos atendidos

| # | Requisito | Onde é atendido |
|---|-----------|-----------------|
| R1 | Tabuleiro 7 × 6 (42 espaços, 21 fichas por jogador) | `Board` ([#1](https://github.com/Denis166dev/Lig-4---Flutter/issues/1)) |
| R2 | Humano = vermelho, CPU = azul | `Player` ([#1](https://github.com/Denis166dev/Lig-4---Flutter/issues/1)) |
| R3 | Humano sempre inicia | `GameController` ([#3](https://github.com/Denis166dev/Lig-4---Flutter/issues/3)) |
| R4 | Escolhe-se a coluna e a ficha cai na linha livre mais baixa | `Board.drop()` ([#1](https://github.com/Denis166dev/Lig-4---Flutter/issues/1)) / UI ([#6](https://github.com/Denis166dev/Lig-4---Flutter/issues/6)) |
| R5 | Jogadores alternam as jogadas | `GameController` ([#3](https://github.com/Denis166dev/Lig-4---Flutter/issues/3)) |
| R6 | Vitória com 4 alinhadas: horizontal, vertical ou diagonal | `WinChecker` ([#2](https://github.com/Denis166dev/Lig-4---Flutter/issues/2)) |
| R7 | Empate com os 42 espaços preenchidos sem vencedor | `WinChecker` ([#2](https://github.com/Denis166dev/Lig-4---Flutter/issues/2)) |
| R8 | Reconhecer o fim da partida e indicar o vencedor | Tela de fim ([#8](https://github.com/Denis166dev/Lig-4---Flutter/issues/8)) |
| R9 | Placar com o número de vitórias de cada jogador | Placar ([#9](https://github.com/Denis166dev/Lig-4---Flutter/issues/9)) |
| R10 | Plataforma diferente de React Native | Flutter / Dart |

## Tecnologias

- **Flutter 3.x / Dart 3** (null safety)
- **provider** (`ChangeNotifier`) para gerenciar o estado
- **shared_preferences** para salvar o placar
- **flutter_test** para testes de unidade e de widget
- **flutter_lints**, `dart format` e **GitHub Actions** para qualidade de código

## Como rodar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) e um emulador Android/iOS ou um celular com depuração USB ativada.

```bash
git clone https://github.com/Denis166dev/Lig-4---Flutter.git
cd Lig-4---Flutter
flutter pub get
flutter run
```

Outros comandos úteis:

```bash
flutter test                  # roda os testes
flutter test --coverage       # testes + cobertura em coverage/lcov.info
tool/check_coverage.sh        # confere a meta de cobertura de lib/core (≥ 90%)
flutter analyze               # análise estática
dart format .                 # formata o código
flutter build apk --release   # gera o APK de release
```

## Arquitetura

A lógica do jogo é escrita em **Dart puro**, sem depender de Flutter. Assim ela pode ser testada isoladamente e reaproveitada pela IA da CPU.

```
lib/
├── main.dart                  # inicialização + Provider
├── app.dart                   # MaterialApp e tema
├── core/                      # regras do jogo (Dart puro)
│   ├── player.dart            # enum Player { human (vermelho), cpu (azul) }
│   ├── board.dart             # grade 6×7, drop(), canDrop(), isFull(), copy()
│   ├── win_checker.dart       # vitória nas 4 direções, linha vencedora e empate
│   └── game_state.dart        # playing | humanWon | cpuWon | draw
├── ai/                        # inteligência da CPU
│   ├── cpu_player.dart        # interface CpuStrategy
│   ├── heuristic_ai.dart      # vencer → bloquear → centro
│   └── minimax_ai.dart        # minimax com poda alfa-beta
├── controller/
│   └── game_controller.dart   # turnos, jogada da CPU, fim de partida
├── data/
│   └── score_repository.dart  # placar salvo com shared_preferences
└── ui/
    ├── colors.dart            # paleta (contrastes conferidos no nível AA)
    ├── theme.dart             # temas claro/escuro (ColorScheme.fromSeed)
    ├── game_screen.dart
    └── widgets/
        ├── board_widget.dart
        ├── disc_widget.dart       # ficha (cor + símbolo) + animação de queda
        ├── scoreboard_widget.dart
        └── turn_indicator.dart
test/
├── core/        # board_test, win_checker_test
├── ai/          # testes da IA
├── controller/  # testes do GameController
├── data/        # testes do ScoreRepository
├── ui/          # testes de widget (inclui o fluxo completo em game_flow_test)
└── roteiro_teste_manual.md
```

### Fluxo de uma jogada

1. O humano toca uma coluna. A jogada só é aceita se a partida estiver em andamento, for a vez do humano e a coluna não estiver cheia.
2. `Board.drop(coluna, vermelho)` → `WinChecker` → o status da partida é atualizado.
3. Se o jogo continua, a vez passa para a CPU: os toques ficam bloqueados e há um atraso de cerca de 500 ms para a jogada parecer natural.
4. `CpuStrategy.chooseColumn(board)` → `drop(coluna, azul)` → `WinChecker`.
5. Quando a partida termina, o placar é incrementado e salvo, as 4 fichas vencedoras são destacadas e aparece a mensagem de vitória, derrota ou empate.

### IA da CPU

- **Nível 1 — heurístico:** joga para vencer se puder; senão bloqueia a vitória imediata do humano; senão prefere as colunas centrais (ordem 3, 2, 4, 1, 5, 0, 6).
- **Nível 2 — minimax com poda alfa-beta:** profundidade de 5 a 6 jogadas, com avaliação por janelas de 4 casas (3 fichas + 1 vazia = +5, 2 fichas + 2 vazias = +2, bônus para a coluna central e penalidade para as ameaças do humano). Roda em um isolate (`compute()`) para não travar a interface.
- (Opcional) seletor de dificuldade **Fácil / Difícil**.

### Placar

- Conta as **vitórias do humano**, as **vitórias da CPU** e os **empates**.
- Fica salvo entre execuções do app (`shared_preferences`).
- **Nova partida** reinicia o tabuleiro e mantém o placar; **Zerar placar** pede confirmação antes de apagar.

### Visual e acessibilidade

- **Tema** a partir da cor do tabuleiro (`ColorScheme.fromSeed`), com **modo claro e escuro** seguindo o sistema.
- Aparece como **"Lig 4"** no launcher, com **ícone** e **splash** próprios. As imagens ficam em `assets/icon/`; para regerar: `dart run flutter_launcher_icons` e `dart run flutter_native_splash:create`.
- A tela fica travada **em retrato**.
- **Leitor de tela (TalkBack/VoiceOver):** cada coluna é um botão com rótulo, por exemplo *"Coluna 4, 2 espaços livres"*.
- **Daltonismo:** além da cor, as fichas têm um símbolo (pessoa = você, robô = CPU).
- **Contraste (WCAG AA):** a borda das fichas tem ≥ 3:1 com o tabuleiro e os textos têm ≥ 4,5:1 com o fundo nos dois modos; os testes de widget conferem com `textContrastGuideline` e as diretrizes de alvo de toque.

## Organização do trabalho

O trabalho é dividido em issues, acompanhadas no [board do projeto](https://github.com/users/Denis166dev/projects/2).

| Milestone | Issues | Entrega |
|-----------|--------|---------|
| **M1 – Fundação** | — (feita direto na `main`) | Projeto criado e CI rodando ✅ |
| **M2 – Lógica e IA** | #1 a #5 | Jogo completo, testado sem interface |
| **M3 – Interface** | #6 a #9 | App jogável no emulador |
| **M4 – Entrega** | #10 a #12 | APK, README, vídeo e prints |

### Labels

| Grupo | Labels |
|-------|--------|
| Área | `logica`, `ia`, `ui`, `placar`, `testes`, `docs` |
| Tipo | `feature`, `chore` |
| Prioridade | `alta`, `média`, `baixa` |
| Pontos (Fibonacci) | `1`, `2`, `3`, `5`, `8`, `13` |
| Situação | `bloqueada`, `opcional` |

### Fluxo no Git

- A branch `main` é protegida. Cada issue é feita numa branch própria, como `feat/1-tabuleiro`, e entra por Pull Request com `Closes #n` na descrição.
- Commits seguem o padrão [Conventional Commits](https://www.conventionalcommits.org/pt-br/): `feat:`, `fix:`, `test:`, `docs:`, `chore:`.
- A CI (formatação, `flutter analyze`, `flutter test` e cobertura de `lib/core` ≥ 90%) precisa estar verde antes do merge.

### Definição de Pronto

- Código formatado e `flutter analyze` sem avisos
- Testes da funcionalidade escritos e passando
- PR revisado por pelo menos 1 colega
- Critérios de aceite da issue conferidos

## Roteiro de teste manual

O passo a passo completo, com a tabela para marcar e o modelo de comentário para registrar o resultado, está em [test/roteiro_teste_manual.md](test/roteiro_teste_manual.md). Resumo:

1. Abrir o app: placar 0 × 0 e vez do vermelho (humano).
2. Tocar uma coluna: a ficha vermelha cai na linha mais baixa livre.
3. A CPU responde com uma ficha azul; enquanto ela "pensa", os toques são ignorados.
4. Encher uma coluna: ela não aceita mais jogadas.
5. Vencer na horizontal, na vertical e nas duas diagonais: o vencedor é anunciado e o placar do humano soma +1.
6. Deixar a CPU vencer: o placar da CPU soma +1.
7. Forçar um empate (42 casas): aparece a mensagem de empate.
8. Fechar e reabrir o app: o placar continua o mesmo.
9. Nova partida: o humano (vermelho) começa de novo.
