import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lig4/ai/cpu_player.dart';
import 'package:lig4/app.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/player.dart';
import 'package:lig4/data/score_repository.dart';
import 'package:lig4/ui/colors.dart';
import 'package:lig4/ui/theme.dart';
import 'package:lig4/ui/widgets/board_widget.dart';
import 'package:lig4/ui/widgets/disc_widget.dart';

/// CPU determinística: sempre joga na coluna 0.
class _ColumnZeroCpu implements CpuStrategy {
  @override
  int chooseColumn(Board board) => 0;
}

/// Monta o app de verdade ([MyApp], com os temas claro e escuro).
Future<GameController> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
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
      child: const MyApp(),
    ),
  );
  return controller;
}

Color _scaffoldBackground(WidgetTester tester) {
  return tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor!;
}

void main() {
  group('leitor de tela', () {
    test('rótulo da coluna no singular, plural e cheia', () {
      expect(BoardWidget.columnLabel(3, 2), 'Coluna 4, 2 espaços livres');
      expect(BoardWidget.columnLabel(0, 1), 'Coluna 1, 1 espaço livre');
      expect(BoardWidget.columnLabel(6, 0), 'Coluna 7, cheia');
    });

    testWidgets('cada coluna é um botão com rótulo que se atualiza', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final controller = await _pumpApp(tester);

      for (var col = 0; col < Board.cols; col++) {
        expect(
          tester.getSemantics(find.byKey(ValueKey('column-$col'))),
          matchesSemantics(
            label: 'Coluna ${col + 1}, 6 espaços livres',
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
      }

      // Toque pela acessibilidade (como o duplo toque do TalkBack).
      tester.semantics.tap(
        find.semantics.byLabel('Coluna 4, 6 espaços livres'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(DiscWidget.fallDuration);

      expect(controller.board.cellAt(Board.rows - 1, 3), Player.human);
      expect(
        tester.getSemantics(find.byKey(const ValueKey('column-3'))).label,
        'Coluna 4, 5 espaços livres',
      );
      // A CPU respondeu na coluna 0.
      expect(
        tester.getSemantics(find.byKey(const ValueKey('column-0'))).label,
        'Coluna 1, 5 espaços livres',
      );

      semantics.dispose();
    });
  });

  testWidgets('fichas se distinguem por símbolo, não só pela cor', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Row(
          children: [
            PlayerToken(player: Player.human, diameter: 40),
            PlayerToken(player: Player.cpu, diameter: 40),
          ],
        ),
      ),
    );

    expect(find.byIcon(PlayerToken.symbolFor(Player.human)), findsOneWidget);
    expect(find.byIcon(PlayerToken.symbolFor(Player.cpu)), findsOneWidget);
    expect(
      PlayerToken.symbolFor(Player.human),
      isNot(PlayerToken.symbolFor(Player.cpu)),
    );
  });

  group('tema', () {
    testWidgets('modo escuro usa o fundo azul-marinho', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await _pumpApp(tester);

      expect(_scaffoldBackground(tester), AppColors.background);
      expect(
        Theme.of(tester.element(find.byType(BoardWidget))).brightness,
        Brightness.dark,
      );
    });

    testWidgets('modo claro usa o fundo claro e texto escuro', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await _pumpApp(tester);

      expect(_scaffoldBackground(tester), AppColors.backgroundLight);
      final text = tester.widget<Text>(find.text('Sua vez'));
      expect(text.style!.color, GameColors.light.onBackground);
    });

    for (final brightness in Brightness.values) {
      testWidgets('contraste de texto e alvos de toque (${brightness.name})', (
        tester,
      ) async {
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final semantics = tester.ensureSemantics();

        await _pumpApp(tester);

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }

    test('a extensão interpola entre claro e escuro', () {
      expect(
        GameColors.dark.lerp(GameColors.light, 1).background,
        GameColors.light.background,
      );
      expect(GameColors.dark.lerp(null, 0.5), GameColors.dark);
      expect(
        GameColors.dark.copyWith(background: AppColors.board).background,
        AppColors.board,
      );
    });
  });
}
