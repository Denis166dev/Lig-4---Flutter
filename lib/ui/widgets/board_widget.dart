import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../controller/game_controller.dart';
import '../../core/board.dart';
import '../colors.dart';
import 'disc_widget.dart';

/// Tabuleiro 7x6 responsivo. Tocar em qualquer altura da coluna joga nela.
class BoardWidget extends StatelessWidget {
  const BoardWidget({super.key});

  /// Diâmetro da ficha em relação ao tamanho da célula.
  static const double discRatio = 0.8;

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

              // Destaque da linha vencedora.
              for (final w in winning)
                Positioned(
                  left: w.col * cell,
                  top: w.row * cell,
                  width: cell,
                  height: cell,
                  child: Center(
                    child: Container(
                      width: cell * discRatio,
                      height: cell * discRatio,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                      ),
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
              Positioned.fill(
                child: Row(
                  children: [
                    for (var col = 0; col < Board.cols; col++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              context.read<GameController>().playHuman(col),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / Board.cols;

    final frame = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)),
      );

    final holes = Path();
    for (var row = 0; row < Board.rows; row++) {
      for (var col = 0; col < Board.cols; col++) {
        holes.addOval(
          Rect.fromCircle(
            center: Offset((col + 0.5) * cell, (row + 0.5) * cell),
            radius: cell * BoardWidget.discRatio / 2,
          ),
        );
      }
    }

    canvas.drawPath(
      Path.combine(PathOperation.difference, frame, holes),
      Paint()..color = AppColors.board,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
