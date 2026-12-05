import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'disc_widget.dart';

/// Anel branco com brilho pulsante sobre uma ficha vencedora.
/// Só aparece depois de [delay], para esperar a ficha terminar de cair.
class WinHighlight extends StatefulWidget {
  const WinHighlight({
    super.key,
    required this.diameter,
    this.delay = DiscWidget.fallDuration,
  });

  final double diameter;
  final Duration delay;

  @override
  State<WinHighlight> createState() => _WinHighlightState();
}

class _WinHighlightState extends State<WinHighlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  Timer? _startTimer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _startTimer = Timer(widget.delay, () {
      if (!mounted) return;
      setState(() => _visible = true);
      _controller.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _startTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_controller.value);
        return Container(
          width: widget.diameter,
          height: widget.diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.3 + 0.5 * t),
                blurRadius: 4 + 12 * t,
                spreadRadius: 1 + 3 * t,
              ),
            ],
          ),
        );
      },
    );
  }
}
