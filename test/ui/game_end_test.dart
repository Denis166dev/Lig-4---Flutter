import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:lig4/ai/cpu_player.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/game_state.dart';
import 'package:lig4/ui/game_screen.dart';

/// CPU de teste: sempre joga na mesma coluna.
class _FixedColumnCpu implements CpuStrategy {
  _FixedColumnCpu(this.column);

  final int column;

  @override
  int chooseColumn(Board board) => column;
}

Future<GameController> _pumpScreen(WidgetTester tester) async {
  final controller = GameController(
    cpu: _FixedColumnCpu(1),
    cpuDelay: Duration.zero,
    runCpuInIsolate: false,
  );
  await tester.pumpWidget(
    ChangeNotifierProvider<GameController>.value(
      value: controller,
      child: const MaterialApp(home: GameScreen()),
    ),
  );
  return controller;
}

/// O humano empilha 4 fichas na coluna 0 e vence na vertical.
Future<void> _forceHumanWin(
  WidgetTester tester,
  GameController controller,
) async {
  for (var i = 0; i < 4; i++) {
    controller.playHuman(0);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump();
  }
  expect(controller.status, GameStatus.humanWon);
}

void main() {
  testWidgets('vitória mostra o diálogo depois da animação', (tester) async {
    final controller = await _pumpScreen(tester);
    await _forceHumanWin(tester, controller);

    // Ainda dentro dos ~600 ms: sem diálogo.
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('result-dialog')), findsNothing);

    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('result-dialog')), findsOneWidget);
    expect(find.text('Você venceu! 🎉'), findsOneWidget);
  });

  testWidgets('Fechar mantém o tabuleiro final bloqueado', (tester) async {
    final controller = await _pumpScreen(tester);
    await _forceHumanWin(tester, controller);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Fechar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const ValueKey('result-dialog')), findsNothing);
    expect(controller.status, GameStatus.humanWon);
    expect(controller.canPlay(2), isFalse);
    expect(find.byKey(const ValueKey('new-game-button')), findsOneWidget);
  });

  testWidgets('Nova partida no diálogo reinicia o tabuleiro', (tester) async {
    final controller = await _pumpScreen(tester);
    await _forceHumanWin(tester, controller);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('result-dialog')),
        matching: find.text('Nova partida'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(controller.status, GameStatus.playing);
    expect(controller.board.moveCount, 0);
    expect(find.byKey(const ValueKey('result-dialog')), findsNothing);
  });

  testWidgets('botão fixo Nova partida reinicia depois do diálogo fechado', (
    tester,
  ) async {
    final controller = await _pumpScreen(tester);
    await _forceHumanWin(tester, controller);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Fechar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.byKey(const ValueKey('new-game-button')));
    await tester.pump();

    expect(controller.status, GameStatus.playing);
    expect(controller.board.moveCount, 0);
    expect(controller.canPlay(0), isTrue);
  });
}
