import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lig4/ai/cpu_player.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/player.dart';
import 'package:lig4/ui/widgets/board_widget.dart';
import 'package:lig4/ui/widgets/turn_indicator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// CPU de mentira: sempre a primeira coluna válida.
class FirstColumnCpu implements CpuStrategy {
  @override
  int chooseColumn(Board board) => board.validColumns().first;
}

GameController buildController() {
  return GameController(
    cpu: FirstColumnCpu(),
    cpuDelay: const Duration(milliseconds: 500),
    runCpuInIsolate: false,
  );
}

Future<void> pumpGame(WidgetTester tester, GameController controller) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<GameController>.value(
      value: controller,
      child: const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TurnIndicator(),
              Expanded(child: Center(child: BoardWidget())),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Toca no meio da coluna [col] do tabuleiro.
Future<void> tapColumn(WidgetTester tester, int col) async {
  final rect = tester.getRect(find.byType(BoardWidget));
  final x = rect.left + (col + 0.5) * rect.width / Board.cols;
  await tester.tapAt(Offset(x, rect.center.dy));
}

void main() {
  testWidgets('na vez do humano o indicador mostra "Sua vez"', (tester) async {
    final controller = buildController();
    addTearDown(controller.dispose);

    await pumpGame(tester, controller);

    expect(find.text('Sua vez'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('durante a vez da CPU, tocar o tabuleiro não adiciona ficha', (
    tester,
  ) async {
    final controller = buildController();
    addTearDown(controller.dispose);
    await pumpGame(tester, controller);

    await tapColumn(tester, 3);
    await tester.pump();

    expect(controller.isCpuThinking, isTrue);
    expect(find.text('CPU pensando...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(controller.board.moveCount, 1);

    // Toque durante a vez da CPU: nada muda.
    await tapColumn(tester, 4);
    await tester.pump();
    expect(controller.board.moveCount, 1);
    expect(controller.board.cellAt(5, 4), isNull);

    // A CPU joga e a vez volta ao humano.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(controller.board.moveCount, 2);
    expect(find.text('Sua vez'), findsOneWidget);
  });

  testWidgets('coluna cheia: vibra e mostra SnackBar sem jogar', (
    tester,
  ) async {
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add('${call.arguments}');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    final controller = buildController();
    addTearDown(controller.dispose);

    // Enche a coluna 0 alternando jogadores (sem formar vitória).
    for (var i = 0; i < Board.rows; i++) {
      controller.board.drop(0, i.isEven ? Player.human : Player.cpu);
    }
    await pumpGame(tester, controller);

    final before = controller.board.moveCount;
    await tapColumn(tester, 0);
    await tester.pump();

    expect(find.text('Coluna cheia'), findsOneWidget);
    expect(haptics, hasLength(1));
    expect(controller.board.moveCount, before);
    expect(controller.isCpuThinking, isFalse);
  });
}
