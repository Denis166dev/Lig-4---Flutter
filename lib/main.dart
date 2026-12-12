import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ai/minimax_ai.dart';
import 'app.dart';
import 'controller/game_controller.dart';
import 'data/score_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // O tabuleiro foi pensado para a tela em pé.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ChangeNotifierProvider(
      create: (_) => GameController(
        cpu: MinimaxAi(),
        scoreRepository: ScoreRepository(prefs),
      ),
      child: const MyApp(),
    ),
  );
}
