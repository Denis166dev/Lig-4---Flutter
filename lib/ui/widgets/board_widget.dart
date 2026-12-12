import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/game_controller.dart';
import '../../core/board.dart';
import '../../core/game_state.dart';
import '../colors.dart';
import 'disc_widget.dart';
import 'win_highlight.dart';

/// Tabuleiro 7x6 responsivo. Tocar em qualquer altura da coluna joga nela.
class BoardWidget extends StatelessWidget {
  const BoardWidget({super.key});

  /// Diâmetro da ficha em relação ao tamanho da célula.
  static const double discRatio = 0.8;

  /// Opacidade das fichas que não fazem parte da linha vencedora.
  static const double dimmedOpacity = 0.4;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<GameController>();

    return AspectRatio(
      aspectRatio: Board.cols / Board.rows,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cell = constraints.maxWidth / Board.cols;
          final board = controller.board;
          final last = controller.lastMove;
          final winning = controller.winningCells;

          return Stack(
            children: [
              // Camada de baixo: as fichas (caem por trás da moldura).
              for (var row = 0; row < Board.rows; row++)
                for (var col = 0; col < Board.cols; col++)
                  if (board.cellAt(row, col) case final player?)
                    Positioned(
                      key: ValueKey('disc-$row-$col'),
                      left: col * cell,
                      top: row * cell,
                      width: cell,
                      height: cell,
                      child: Center(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 300),
                          opacity:
                              winning.isNotEmpty &&
                                  !winning.contains((row: row, col: col))
                              ? dimmedOpacity
                              : 1,
                          child: DiscWidget(
                            player: player,
                            diameter: cell * discRatio,
                            fallDistance:
                                (last != null &&
                                    last.row == row &&
                                    last.col == col)
                                ? (row + 1) * cell
                                : 0,
                          ),
                        ),
                      ),
                    ),

              // Destaque pulsante da linha vencedora.
              for (final w in winning)
                Positioned(
                  key: ValueKey('win-${w.row}-${w.col}'),
                  left: w.col * cell,
                  top: w.row * cell,
                  width: cell,
                  height: cell,
                  child: IgnorePointer(
                    child: Center(
                      child: WinHighlight(diameter: cell * discRatio),
                    ),
                  ),
                ),

              // Moldura com os furos.
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _BoardPainter()),
                ),
              ),

              // Camada de cima: uma faixa de toque por coluna.
              // Defesa extra: durante a vez da CPU o tabuleiro ignora toques
              // (o controller também checa em canPlay).
              Positioned.fill(
                child: AbsorbPointer(
                  absorbing: controller.isCpuThinking,
                  child: Row(
                    children: [
                      for (var col = 0; col < Board.cols; col++)
                        Expanded(
                          child: Semantics(
                            key: ValueKey('column-$col'),
                            label: columnLabel(col, board.freeCellsIn(col)),
                            button: true,
                            enabled: !controller.isCpuThinking,
                            excludeSemantics: true,
                            onTap: () => _onColumnTap(context, col),
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _onColumnTap(context, col),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Texto lido pelo leitor de tela (TalkBack/VoiceOver) para a coluna.
  static String columnLabel(int col, int freeCells) {
    final free = switch (freeCells) {
      0 => 'cheia',
      1 => '1 espaço livre',
      _ => '$freeCells espaços livres',
    };
    return 'Coluna ${col + 1}, $free';
  }

  /// Joga na coluna; se ela estiver cheia (na vez do humano), avisa o usuário.
  void _onColumnTap(BuildContext context, int col) {
    final controller = context.read<GameController>();

    if (controller.canPlay(col)) {
      controller.playHuman(col);
      return;
    }

    final columnFull =
        controller.status == GameStatus.playing &&
        !controller.isCpuThinking &&
        !controller.board.canDrop(col);
    if (!columnFull) return;

    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Coluna cheia'),
          duration: Duration(seconds: 1),
        ),
      );
  }
}

class _BoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / Board.cols;

    // Moldura + furos num único path com preenchimento par-ímpar: cada furo
    // fica dentro da moldura, então é recortado. Evita Path.combine, que não
    // recorta os furos no renderizador web.
    final frame = Path()
      ..fillType = PathFillType.evenOdd
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      );

    for (var row = 0; row < Board.rows; row++) {
      for (var col = 0; col < Board.cols; col++) {
        frame.addOval(
          Rect.fromCircle(
            center: Offset((col + 0.5) * cell, (row + 0.5) * cell),
            radius: cell * BoardWidget.discRatio / 2,
          ),
        );
      }
    }

    canvas.drawPath(frame, Paint()..color = AppColors.board);

    // Contorno da moldura e dos furos: mantém o tabuleiro legível sobre o
    // fundo claro (o amarelo sozinho tem pouco contraste com ele).
    canvas.drawPath(
      frame,
      Paint()
        ..color = AppColors.boardOutline
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.03,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
