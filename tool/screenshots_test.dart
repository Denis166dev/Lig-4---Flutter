// Gera os prints do README em screenshots/.
//
// Fica fora de test/ de propósito: a renderização de fontes muda entre
// sistemas, então isto não roda na CI. Para regerar:
//
//   flutter test --update-goldens tool/screenshots_test.dart
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lig4/ai/cpu_player.dart';
import 'package:lig4/controller/game_controller.dart';
import 'package:lig4/core/board.dart';
import 'package:lig4/core/game_state.dart';
import 'package:lig4/data/score_repository.dart';
import 'package:lig4/ui/game_screen.dart';
import 'package:lig4/ui/theme.dart';

/// CPU roteirizada: joga as colunas da lista, na ordem.
class _ScriptedCpu implements CpuStrategy {
  _ScriptedCpu(this._columns);

  final List<int> _columns;
  int _next = 0;

  @override
  int chooseColumn(Board board) => _columns[_next++];
}

/// Carrega Roboto e os ícones do SDK para o print não sair com caixinhas.
Future<void> _loadFonts() async {
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts';
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final file in files) {
      final bytes = File('$fonts/$file').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await load('Roboto', [
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
  ]);
  await load('MaterialIcons', ['MaterialIcons-Regular.otf']);

  // Emoji do diálogo de vitória (🎉), se o sistema tiver a fonte.
  const emoji = '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf';
  if (File(emoji).existsSync()) {
    final loader = FontLoader('NotoColorEmoji')
      ..addFont(
        Future.value(ByteData.sublistView(File(emoji).readAsBytesSync())),
      );
    await loader.load();
  }
}

/// Mesmo app de `MyApp`, com fallback de emoji nos textos.
Widget _app() {
  final base = buildTheme(Brightness.light);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: base.copyWith(
      textTheme: base.textTheme.apply(fontFamilyFallback: ['NotoColorEmoji']),
    ),
    home: const GameScreen(),
  );
}

Future<GameController> _pumpApp(
  WidgetTester tester, {
  required List<int> cpuColumns,
  Map<String, Object> savedScore = const {},
}) async {
  // Tela de celular comum: 360 × 800 dp com densidade 3.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  // O arquivo fica fora de test/, mas roda com flutter test.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(savedScore);
  final prefs = await SharedPreferences.getInstance();
  final controller = GameController(
    cpu: _ScriptedCpu(cpuColumns),
    cpuDelay: Duration.zero,
    runCpuInIsolate: false,
    scoreRepository: ScoreRepository(prefs),
  );
  await tester.pumpWidget(
    ChangeNotifierProvider<GameController>.value(
      value: controller,
      child: _app(),
    ),
  );
  return controller;
}

/// Faz as jogadas do humano, deixando a CPU responder a cada uma.
Future<void> _play(
  WidgetTester tester,
  GameController controller,
  List<int> humanColumns,
) async {
  for (final column in humanColumns) {
    controller.playHuman(column);
    await tester.pump(const Duration(milliseconds: 10));
    await tester.pump();
  }
}

/// Espera as animações e o diálogo de fim de partida.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  // Os testes desligam as sombras por padrão; no print elas fazem falta.
  debugDisableShadows = false;
  for (final view in tester.binding.renderViews) {
    view.markNeedsPaint();
  }
  await tester.pump();
  try {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../screenshots/$name.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('partida em andamento', (tester) async {
    final controller = await _pumpApp(
      tester,
      cpuColumns: [3, 2, 4, 3],
      savedScore: const {
        'score.humanWins': 3,
        'score.cpuWins': 2,
        'score.draws': 1,
      },
    );
    await _play(tester, controller, [3, 4, 2, 5]);
    await _settle(tester);
    await _shot(tester, '01_partida');
  });

  testWidgets('vitória do humano', (tester) async {
    final controller = await _pumpApp(tester, cpuColumns: [2, 4, 2]);
    await _play(tester, controller, [3, 3, 3, 3]);
    expect(controller.status, GameStatus.humanWon);
    await _settle(tester);
    await _shot(tester, '02_vitoria');
  });

  testWidgets('vitória da CPU', (tester) async {
    final controller = await _pumpApp(tester, cpuColumns: [0, 0, 0, 0]);
    await _play(tester, controller, [1, 2, 4, 5]);
    expect(controller.status, GameStatus.cpuWon);
    await _settle(tester);
    await _shot(tester, '03_derrota');
  });

  testWidgets('empate', (tester) async {
    // Sequência de 42 jogadas que enche o tabuleiro sem ninguém alinhar 4.
    final controller = await _pumpApp(
      tester,
      cpuColumns: [
        4,
        0,
        2,
        5,
        0,
        1,
        0,
        5,
        5,
        1,
        2,
        6,
        6,
        3,
        2,
        3,
        3,
        4,
        1,
        2,
        0,
      ],
    );
    await _play(tester, controller, [
      5, 5, 6, 4, 5, 4, 1, 4, 6, 3, 1, 2, 2, 6, 6, 0, 0, 3, 3, 4, 1, //
    ]);
    expect(controller.status, GameStatus.draw);
    await _settle(tester);
    await _shot(tester, '04_empate');
  });

  testWidgets('placar depois de fechar o diálogo', (tester) async {
    final controller = await _pumpApp(
      tester,
      cpuColumns: [2, 4, 2],
      savedScore: const {
        'score.humanWins': 4,
        'score.cpuWins': 2,
        'score.draws': 1,
      },
    );
    await _play(tester, controller, [3, 3, 3, 3]);
    await _settle(tester);
    await tester.tap(find.text('Fechar'));
    await _settle(tester);
    await _shot(tester, '05_placar');
  });
}
