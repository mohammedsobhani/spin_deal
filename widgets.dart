import 'dart:math';
import 'package:flutter/material.dart';
import 'theme.dart';

/// The signature element: a balance beam. The problem (left) must outweigh
/// the cost and risk (right) before the customer will act.
class BalanceBeam extends StatelessWidget {
  final int value, cost;
  const BalanceBeam({super.key, required this.value, required this.cost});

  @override
  Widget build(BuildContext context) {
    final target = ((cost - value) / 120).clamp(-0.4, 0.4).toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: target),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutBack,
      builder: (context, angle, _) => CustomPaint(
        size: const Size(180, 96),
        painter: _BeamPainter(angle, value, cost),
      ),
    );
  }
}

class _BeamPainter extends CustomPainter {
  final double angle;
  final int value, cost;
  _BeamPainter(this.angle, this.value, this.cost);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.38;
    final half = size.width * 0.38;
    final dx = half * cos(angle);
    final dy = half * sin(angle);
    final left = Offset(cx - dx, cy - dy);
    final right = Offset(cx + dx, cy + dy);

    final stand = Path()
      ..moveTo(cx, cy)
      ..lineTo(cx - 14, size.height - 20)
      ..lineTo(cx + 14, size.height - 20)
      ..close();
    canvas.drawPath(stand, Paint()..color = ink.withAlpha(40));

    canvas.drawLine(
      left,
      right,
      Paint()
        ..color = ink
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(Offset(cx, cy), 5, Paint()..color = ink);

    void pan(Offset end, Color color, String label) {
      final hang = Offset(end.dx, end.dy + 20);
      canvas.drawLine(end, hang, Paint()..color = ink.withAlpha(120)..strokeWidth = 1.5);
      canvas.drawCircle(hang, 11, Paint()..color = color);
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, hang - Offset(tp.width / 2, tp.height / 2));
    }

    pan(left, const Color(0xFF2E9E6B), '$value');
    pan(right, const Color(0xFFC8383F), '$cost');

    void caption(String text, double x) {
      final tp = TextPainter(
        text: TextSpan(text: text, style: TextStyle(color: ink.withAlpha(200), fontSize: 10)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, size.height - 14));
    }

    caption('Problem', size.width * 0.16);
    caption('Cost + risk', size.width * 0.84);
  }

  @override
  bool shouldRepaint(_BeamPainter old) =>
      old.angle != angle || old.value != value || old.cost != cost;
}

class Meter extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const Meter(this.label, this.value, this.color, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          SizedBox(width: 58, child: Text(label, style: const TextStyle(fontSize: 12))),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / 100,
                minHeight: 8,
                color: color,
                backgroundColor: color.withAlpha(40),
              ),
            ),
          ),
        ]),
      );
}

class Stars extends StatelessWidget {
  final int count;
  final double size;
  const Stars(this.count, {super.key, this.size = 20});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++)
            Icon(i < count ? Icons.star_rounded : Icons.star_outline_rounded,
                size: size, color: const Color(0xFFD98A0B)),
        ],
      );
}
