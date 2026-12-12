import 'package:material_ui/material_ui.dart';

import 'ui/game_screen.dart';
import 'ui/theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lig 4',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: const GameScreen(),
    );
  }
}
