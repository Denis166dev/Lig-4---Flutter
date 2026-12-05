import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'ai/minimax_ai.dart';
import 'controller/game_controller.dart';
import 'ui/colors.dart';
import 'ui/game_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => GameController(cpu: MinimaxAi()),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lig 4',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.board),
      ),
      home: const GameScreen(),
    );
  }
}
