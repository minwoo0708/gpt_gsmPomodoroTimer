import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// 남은 시간을 줄어드는 원형 호와 숫자로 보여 준다.
class TimerDial extends StatelessWidget {
  const TimerDial({
    super.key,
    required this.label,
    required this.remaining,
    required this.ratio,
    required this.color,
  });

  final String label;
  final Duration remaining;
  final double ratio;
  final Color color;

  /// 초 단위로 올림해, 막 시작했을 때 25:00이 보이고 0:00에서 끝나게 한다.
  static String format(Duration duration) {
    final seconds = (duration.inMilliseconds / 1000).ceil();
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');
    return '$mm:$ss';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: AspectRatio(
        aspectRatio: 1,
        child: CustomPaint(
          painter: _DialPainter(
            ratio: ratio,
            color: color,
            trackColor: theme.colorScheme.surfaceContainerHighest,
          ),
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(color: color),
                  ),
                  Text(
                    format(remaining),
                    style: theme.textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.ratio,
    required this.color,
    required this.trackColor,
  });

  final double ratio;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, 2 * pi, false, paint..color = trackColor);
    canvas.drawArc(rect, -pi / 2, 2 * pi * ratio, false, paint..color = color);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.ratio != ratio || old.color != color || old.trackColor != trackColor;
}
