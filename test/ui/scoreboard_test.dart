import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lig4/ai/cpu_player.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/data/score_repository.dart';
import 'package:lig4/ui/widgets/scoreboard_widget.dart';

class _FixedColumnCpu implements CpuStrategy {
  @override
  int chooseColumn(Board board) => 1;
}

Future<GameController> _pump(
  WidgetTester tester,
  Map<String, Object> initial,
) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  final controller = GameController(
    cpu: _FixedColumnCpu(),
    cpuDelay: Duration.zero,
    runCpuInIsolate: false,
    scoreRepository: ScoreRepository(prefs),
  );
  addTearDown(controller.dispose);

  await tester.pumpWidget(
    ChangeNotifierProvider<GameController>.value(
      value: controller,
      child: const MaterialApp(home: Scaffold(body: ScoreboardWidget())),
    ),
  );
  return controller;
}

String? _textOf(WidgetTester tester, String key) {
  return tester.widget<Text>(find.byKey(ValueKey(key))).data;
}

void main() {
  const saved = {'score.humanWins': 2, 'score.cpuWins': 1, 'score.draws': 3};

  testWidgets('mostra vitórias de cada lado e os empates', (tester) async {
    await _pump(tester, saved);

    expect(_textOf(tester, 'score-human'), '2');
    expect(_textOf(tester, 'score-cpu'), '1');
    expect(find.text('Empates: 3'), findsOneWidget);
  });

  testWidgets('sem dados salvos mostra 0 × 0 e 0 empates', (tester) async {
    await _pump(tester, {});

    expect(_textOf(tester, 'score-human'), '0');
    expect(_textOf(tester, 'score-cpu'), '0');
    expect(find.text('Empates: 0'), findsOneWidget);
  });

  testWidgets('Zerar placar pede confirmação e Cancelar mantém', (
    tester,
  ) async {
    final controller = await _pump(tester, saved);

    await tester.tap(find.byKey(const ValueKey('reset-score-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reset-score-dialog')), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('reset-score-dialog')), findsNothing);
    expect(controller.score.humanWins, 2);
    expect(_textOf(tester, 'score-human'), '2');
  });

  testWidgets('confirmar zera o placar', (tester) async {
    final controller = await _pump(tester, saved);

    await tester.tap(find.byKey(const ValueKey('reset-score-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reset-score-confirm')));
    await tester.pumpAndSettle();

    expect(controller.score, const Score());
    expect(_textOf(tester, 'score-human'), '0');
    expect(find.text('Empates: 0'), findsOneWidget);
  });
}
