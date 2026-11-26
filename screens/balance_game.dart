import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../engine.dart';
import '../models.dart';
import '../progress.dart';
import '../theme.dart';
import '../widgets.dart';
import 'result.dart';

class BalanceGameScreen extends StatefulWidget {
  final Scenario scenario;
  final Set<String> hypotheses;

  const BalanceGameScreen(this.scenario, this.hypotheses, {super.key});

  @override
  State<BalanceGameScreen> createState() => _BalanceGameScreenState();
}

class _BalanceGameScreenState extends State<BalanceGameScreen> {
  late final GameState game;
  ProblemDef? selectedProblem;
  bool navigated = false;

  @override
  void initState() {
    super.initState();
    game = GameState(
      widget.scenario,
      widget.hypotheses,
      lastOpening: Progress.i.lastOpening,
    );
    game.addListener(_onGameChange);
    game.open(openings.first);
  }

  @override
  void dispose() {
    game.removeListener(_onGameChange);
    super.dispose();
  }

  void _onGameChange() {
    if (!game.finished || navigated) return;
    navigated = true;
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(game)),
      );
    });
  }

  void _discoverProblem(String id) {
    if (game.finished || game.discovered.contains(id)) return;
    final problem = widget.scenario.problems.firstWhere((p) => p.id == id);
    game.askProblem(problem);
    setState(() => selectedProblem = problem);
  }

  void _perform(VoidCallback action) {
    if (game.finished) return;
    action();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: game,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(widget.scenario.title),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${game.turnsLeft} moves',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              _status(),
              _arena(),
              _customerReply(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 18),
                  child: _actions(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _status() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
      child: Row(
        children: [
          Expanded(child: Meter('Trust', game.trust, const Color(0xFF2F6FED))),
          const SizedBox(width: 14),
          Expanded(
            child: Meter('Patience', game.patience, const Color(0xFFD98A0B)),
          ),
        ],
      ),
    );
  }

  Widget _arena() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SizedBox(
        height: 224,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _BalanceArena(
                    value: game.problemValue,
                    cost: game.s.cost,
                    trust: game.trust,
                    customer: game.s.customer,
                  ),
                ),
              ),
              Positioned(
                left: constraints.maxWidth * 0.06,
                top: constraints.maxHeight * 0.59,
                width: constraints.maxWidth * 0.39,
                height: constraints.maxHeight * 0.35,
                child: DragTarget<String>(
                  onAcceptWithDetails: (details) =>
                      _discoverProblem(details.data),
                  builder: (context, candidates, rejected) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: candidates.isEmpty
                          ? Colors.transparent
                          : const Color(0x44FFC85A),
                      borderRadius: BorderRadius.circular(18),
                      border: candidates.isEmpty
                          ? null
                          : Border.all(
                              color: const Color(0xFFFFC85A),
                              width: 3,
                            ),
                    ),
                    child: candidates.isEmpty
                        ? const SizedBox.expand()
                        : const Center(
                            child: Icon(
                              Icons.add_circle_outline,
                              color: Color(0xFF0F2A3A),
                              size: 36,
                            ),
                          ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 12,
                child: _arenaPill(
                  'PROBLEM  ${game.problemValue}',
                  const Color(0xFF247C5A),
                ),
              ),
              Positioned(
                top: 8,
                right: 12,
                child: _arenaPill(
                  'COST  ${game.s.cost}',
                  const Color(0xFFB63B40),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _arenaPill(String text, Color color) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  Widget _customerReply() {
    final reply = game.log.reversed
        .where((message) => message.who == 'cust')
        .map((message) => message.text)
        .firstOrNull;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ink.withAlpha(30)),
      ),
      child: Text(
        reply == null
            ? 'Drag a customer problem onto the left pan.'
            : '"$reply"',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13),
      ),
    );
  }

  Widget _actions() {
    if (game.finished) {
      return const Center(child: Text('Deal complete!'));
    }

    final unseen = widget.scenario.problems
        .where((problem) => !game.discovered.contains(problem.id))
        .toList();
    final selected = selectedProblem;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (unseen.isNotEmpty) ...[
          const Text(
            'Drag a problem onto the left pan',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 8),
          for (final problem in unseen) _problemCard(problem),
        ],
        if (selected != null && game.discovered.contains(selected.id)) ...[
          const SizedBox(height: 12),
          Text(
            'Grow: ${selected.name}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 4),
          for (final line in selected.imps)
            if (!game.used.contains(line.id))
              _actionCard(
                line.text,
                'IMPLICATION  +${line.value}',
                const Color(0xFFC8383F),
                () => _perform(() => game.askImplication(selected, line)),
              ),
          for (final line in selected.pays)
            if (!game.used.contains(line.id))
              _actionCard(
                line.text,
                'NEED-PAYOFF',
                const Color(0xFF2E9E6B),
                () => _perform(() => game.askPayoff(selected, line)),
              ),
          if (game.explicit.contains(selected.id) &&
              !game.benefitGiven.contains(selected.id))
            _actionCard(
              selected.benefit,
              'MATCH THE NEED',
              const Color(0xFF7A52C7),
              () => _perform(() => game.pitchBenefit(selected)),
            ),
        ],
        const SizedBox(height: 14),
        const Text(
          'Close the deal',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 8),
        _actionCard(
          'Ask if anything else needs to be covered.',
          'CHECK CONCERNS',
          const Color(0xFF3D4F5C),
          () => _perform(game.checkConcerns),
        ),
        _actionCard(
          'Recap the problems the customer wants to solve.',
          'SUMMARIZE',
          const Color(0xFF3D4F5C),
          () => _perform(game.summarize),
        ),
        _actionCard(
          game.realistic > 0
              ? 'Propose: ${levelNames[game.realistic]}'
              : 'Build more value before proposing.',
          'CLOSE DEAL',
          const Color(0xFF16506B),
          game.realistic > 0
              ? () => _perform(() => game.propose(game.realistic))
              : () {},
          enabled: game.realistic > 0,
        ),
      ],
    );
  }

  Widget _problemCard(ProblemDef problem) {
    final card = _actionCard(
      problem.q.text,
      'DRAG TO THE LEFT PAN  +${problem.base}',
      const Color(0xFF247C5A),
      () => _discoverProblem(problem.id),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Draggable<String>(
        data: problem.id,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: math.min(MediaQuery.sizeOf(context).width - 40, 390),
            child: card,
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: card),
        child: card,
      ),
    );
  }

  Widget _actionCard(
    String text,
    String label,
    Color color,
    VoidCallback onTap, {
    bool enabled = true,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 7),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(13),
        side: BorderSide(color: color.withAlpha(enabled ? 110 : 45)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: enabled && !game.finished ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(text, style: const TextStyle(fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceArena extends StatelessWidget {
  final int value;
  final int cost;
  final int trust;
  final String customer;

  const _BalanceArena({
    required this.value,
    required this.cost,
    required this.trust,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    final angle = ((cost - value) / math.max(cost, 70) * 0.8)
        .clamp(-0.42, 0.42)
        .toDouble();
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: angle),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, animatedAngle, _) => CustomPaint(
        painter: _ArenaPainter(animatedAngle, value, cost, trust, customer),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _ArenaPainter extends CustomPainter {
  final double angle;
  final int value;
  final int cost;
  final int trust;
  final String customer;

  _ArenaPainter(this.angle, this.value, this.cost, this.trust, this.customer);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFBFE8F4), Color(0xFFF7E9C8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );

    final sunPaint = Paint()..color = const Color(0xFFFFD66B);
    canvas.drawCircle(Offset(w * 0.12, h * 0.22), 19, sunPaint);
    _cloud(canvas, Offset(w * 0.38, h * 0.21));
    _cloud(canvas, Offset(w * 0.64, h * 0.12));

    final ground = Path()
      ..moveTo(0, h * 0.77)
      ..quadraticBezierTo(w * 0.5, h * 0.70, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ground, Paint()..color = const Color(0xFF9AC98D));
    canvas.drawLine(
      Offset(0, h * 0.78),
      Offset(w, h * 0.78),
      Paint()
        ..color = const Color(0xFF6DAB6B)
        ..strokeWidth = 3,
    );

    _drawCustomer(canvas, Offset(w * 0.82, h * 0.36), trust);

    final center = Offset(w * 0.49, h * 0.56);
    final half = w * 0.34;
    final dx = half * math.cos(angle);
    final dy = half * math.sin(angle);
    final left = Offset(center.dx - dx, center.dy - dy);
    final right = Offset(center.dx + dx, center.dy + dy);

    final stand = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx - 25, h * 0.79)
      ..lineTo(center.dx + 25, h * 0.79)
      ..close();
    canvas.drawPath(stand, Paint()..color = const Color(0xFF526D78));
    canvas.drawLine(
      left,
      right,
      Paint()
        ..color = const Color(0xFF634A36)
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      center,
      9,
      Paint()..color = const Color(0xFFFFB94D),
    );
    _drawPan(canvas, left, value, const Color(0xFF2E9E6B));
    _drawPan(canvas, right, cost, const Color(0xFFC8383F));

    _drawLabel(
      canvas,
      customer,
      Offset(w * 0.82, h * 0.55),
      const Color(0xFF0F2A3A),
      11,
    );
  }

  void _cloud(Canvas canvas, Offset center) {
    final paint = Paint()..color = Colors.white.withAlpha(190);
    canvas.drawCircle(center, 10, paint);
    canvas.drawCircle(center + const Offset(11, -4), 13, paint);
    canvas.drawCircle(center + const Offset(24, 1), 9, paint);
    canvas.drawRect(
      Rect.fromLTRB(center.dx - 1, center.dy, center.dx + 23, center.dy + 8),
      paint,
    );
  }

  void _drawCustomer(Canvas canvas, Offset center, int trust) {
    final skin = Paint()..color = const Color(0xFFE9B789);
    final dark = Paint()..color = const Color(0xFF314A5A);
    final face = Paint()
      ..color = trust >= 60 ? const Color(0xFF34785E) : const Color(0xFF55616A);

    canvas.drawOval(
      Rect.fromCenter(
          center: center + const Offset(0, 29), width: 52, height: 42),
      dark,
    );
    canvas.drawCircle(center, 19, skin);
    canvas.drawArc(
      Rect.fromCenter(
          center: center + const Offset(0, 4), width: 12, height: 7),
      0,
      math.pi,
      false,
      Paint()
        ..color = face.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(
      center + const Offset(-6, -2),
      1.8,
      Paint()..color = const Color(0xFF243746),
    );
    canvas.drawCircle(
      center + const Offset(6, -2),
      1.8,
      Paint()..color = const Color(0xFF243746),
    );
    canvas.drawArc(
      Rect.fromCenter(
          center: center + const Offset(0, -8), width: 38, height: 19),
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = const Color(0xFF5C3C2E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
  }

  void _drawPan(Canvas canvas, Offset end, int amount, Color color) {
    final cord = Paint()
      ..color = const Color(0xFF715640)
      ..strokeWidth = 2;
    final panCenter = end + const Offset(0, 45);
    canvas.drawLine(end, panCenter + const Offset(-20, 0), cord);
    canvas.drawLine(end, panCenter + const Offset(20, 0), cord);

    final blockCount = amount <= 0 ? 0 : (amount / 8).ceil().clamp(1, 6);
    for (var i = 0; i < blockCount; i++) {
      final row = i ~/ 3;
      final col = i % 3;
      final block = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          panCenter.dx - 13 + col * 9,
          panCenter.dy - 26 - row * 9,
          8,
          8,
        ),
        const Radius.circular(2),
      );
      canvas.drawRRect(block, Paint()..color = color);
      canvas.drawRRect(
        block,
        Paint()
          ..color = Colors.white.withAlpha(90)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    final bowl = Rect.fromCenter(
      center: panCenter,
      width: 58,
      height: 17,
    );
    canvas.drawOval(bowl, Paint()..color = color);
    canvas.drawOval(
      bowl,
      Paint()
        ..color = Colors.white.withAlpha(180)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _drawLabel(
      canvas,
      '$amount',
      panCenter + const Offset(0, 18),
      const Color(0xFF0F2A3A),
      11,
    );
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center,
    Color color,
    double fontSize,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(_ArenaPainter oldDelegate) =>
      oldDelegate.angle != angle ||
      oldDelegate.value != value ||
      oldDelegate.cost != cost ||
      oldDelegate.trust != trust ||
      oldDelegate.customer != customer;
}
