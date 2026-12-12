import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lig4/ai/cpu_player.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/game_state.dart';
import 'package:lig4/core/player.dart';
import 'package:lig4/data/score_repository.dart';
import 'package:lig4/ui/game_screen.dart';
import 'package:lig4/ui/widgets/board_widget.dart';
import 'package:lig4/ui/widgets/disc_widget.dart';

/// CPU determinística: sempre joga na coluna 0.
class _ColumnZeroCpu implements CpuStrategy {
  @override
  int chooseColumn(Board board) => 0;
}

/// Monta a tela inteira (placar + tabuleiro + botões), como no app,
/// com o placar salvo num SharedPreferences de mentira.
Future<(GameController, SharedPreferences)> _pumpApp(
  WidgetTester tester, {
  Map<String, Object> saved = const {},
}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final controller = GameController(
    cpu: _ColumnZeroCpu(),
    cpuDelay: Duration.zero,
    runCpuInIsolate: false,
    scoreRepository: ScoreRepository(prefs),
  );
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    ChangeNotifierProvider<GameController>.value(
      value: controller,
      child: const MaterialApp(home: GameScreen()),
    ),
  );
  return (controller, prefs);
}

/// Toca no meio da coluna [col] e deixa a CPU responder.
Future<void> _tapColumn(WidgetTester tester, int col) async {
  final rect = tester.getRect(find.byType(BoardWidget));
  final x = rect.left + (col + 0.5) * rect.width / Board.cols;
  await tester.tapAt(Offset(x, rect.center.dy));
  // Resposta da CPU (cpuDelay zero) e animação de queda.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(DiscWidget.fallDuration);
}

/// Espera o anúncio do resultado (aparece depois da animação).
Future<void> _waitForDialog(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 400));
}

Player? _discAt(WidgetTester tester, int row, int col) {
  final finder = find.descendant(
    of: find.byKey(ValueKey('disc-$row-$col')),
    matching: find.byType(DiscWidget),
  );
  if (finder.evaluate().isEmpty) return null;
  return tester.widget<DiscWidget>(finder).player;
}

String? _textOf(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(ValueKey(key))).data;
}

void main() {
  testWidgets('abre com placar 0 × 0 e vez do humano', (tester) async {
    final (controller, _) = await _pumpApp(tester);

    expect(_textOf(tester, 'score-human'), '0');
    expect(_textOf(tester, 'score-cpu'), '0');
    expect(find.text('Sua vez'), findsOneWidget);
    expect(controller.currentPlayer, Player.human);
  });

  testWidgets('tocar uma coluna adiciona ficha vermelha e a CPU responde '
      'com azul', (tester) async {
    final (controller, _) = await _pumpApp(tester);

    await _tapColumn(tester, 3);

    // Vermelha na linha mais baixa da coluna tocada.
    expect(_discAt(tester, Board.rows - 1, 3), Player.human);
    // Azul na coluna escolhida pela CPU.
    expect(_discAt(tester, Board.rows - 1, 0), Player.cpu);
    expect(find.byType(DiscWidget), findsNWidgets(2));

    // A vez volta ao humano.
    expect(controller.currentPlayer, Player.human);
    expect(controller.isCpuThinking, isFalse);
    expect(find.text('Sua vez'), findsOneWidget);
  });

  testWidgets('vitória do humano mostra o diálogo e soma no placar', (
    tester,
  ) async {
    final (controller, prefs) = await _pumpApp(tester);

    // H3, C0, H3, C0, H3, C0, H3: o humano fecha 4 na vertical.
    for (var i = 0; i < 4; i++) {
      await _tapColumn(tester, 3);
    }
    expect(controller.status, GameStatus.humanWon);

    await _waitForDialog(tester);
    expect(find.byKey(const ValueKey('result-dialog')), findsOneWidget);
    expect(find.text('Você venceu! 🎉'), findsOneWidget);

    expect(_textOf(tester, 'score-human'), '1');
    expect(_textOf(tester, 'score-cpu'), '0');
    expect(prefs.getInt(ScoreRepository.humanWinsKey), 1);
  });

  testWidgets('vitória da CPU mostra o diálogo e soma no placar da CPU', (
    tester,
  ) async {
    final (controller, prefs) = await _pumpApp(tester);

    // O humano alterna entre as colunas 1 e 2 (sem alinhar 4)
    // enquanto a CPU empilha 4 na coluna 0.
    for (final col in [1, 2, 1, 2]) {
      await _tapColumn(tester, col);
    }
    expect(controller.status, GameStatus.cpuWon);

    await _waitForDialog(tester);
    expect(find.text('A CPU venceu!'), findsOneWidget);

    expect(_textOf(tester, 'score-human'), '0');
    expect(_textOf(tester, 'score-cpu'), '1');
    expect(prefs.getInt(ScoreRepository.cpuWinsKey), 1);
  });

  testWidgets('Nova partida no diálogo mantém o placar e devolve a vez ao '
      'humano', (tester) async {
    final (controller, _) = await _pumpApp(tester);
    for (var i = 0; i < 4; i++) {
      await _tapColumn(tester, 3);
    }
    await _waitForDialog(tester);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('result-dialog')),
        matching: find.text('Nova partida'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(DiscWidget), findsNothing);
    expect(controller.currentPlayer, Player.human);
    expect(find.text('Sua vez'), findsOneWidget);
    expect(_textOf(tester, 'score-human'), '1');
  });

  testWidgets('placar salvo é carregado ao abrir o app', (tester) async {
    await _pumpApp(
      tester,
      saved: {
        ScoreRepository.humanWinsKey: 4,
        ScoreRepository.cpuWinsKey: 2,
        ScoreRepository.drawsKey: 1,
      },
    );

    expect(_textOf(tester, 'score-human'), '4');
    expect(_textOf(tester, 'score-cpu'), '2');
    expect(find.text('Empates: 1'), findsOneWidget);
  });

  testWidgets('Zerar placar pede confirmação e zera a tela e o armazenamento', (
    tester,
  ) async {
    final (controller, prefs) = await _pumpApp(
      tester,
      saved: {
        ScoreRepository.humanWinsKey: 3,
        ScoreRepository.cpuWinsKey: 5,
        ScoreRepository.drawsKey: 2,
      },
    );

    await tester.tap(find.byKey(const ValueKey('reset-score-button')));
    await tester.pumpAndSettle();

    // Pede confirmação antes de apagar.
    expect(find.byKey(const ValueKey('reset-score-dialog')), findsOneWidget);
    expect(find.text('Zerar placar?'), findsOneWidget);
    expect(_textOf(tester, 'score-human'), '3');

    await tester.tap(find.byKey(const ValueKey('reset-score-confirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('reset-score-dialog')), findsNothing);
    expect(controller.score, const Score());
    expect(_textOf(tester, 'score-human'), '0');
    expect(_textOf(tester, 'score-cpu'), '0');
    expect(find.text('Empates: 0'), findsOneWidget);
    expect(prefs.getInt(ScoreRepository.humanWinsKey), isNull);
    expect(prefs.getInt(ScoreRepository.cpuWinsKey), isNull);
    expect(prefs.getInt(ScoreRepository.drawsKey), isNull);
  });
}
