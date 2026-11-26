import 'package:flutter/material.dart';
import '../data.dart';
import '../engine.dart';
import '../models.dart';
import '../progress.dart';
import '../theme.dart';
import '../widgets.dart';
import 'plan.dart';

class ResultScreen extends StatefulWidget {
  final GameState g;
  const ResultScreen(this.g, {super.key});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  GameState get g => widget.g;

  @override
  void initState() {
    super.initState();
    Progress.i.record(g.s.id, g.stars, g.openingId);
  }

  @override
  Widget build(BuildContext context) {
    final s = g.s;
    final idx = scenarios.indexWhere((e) => e.id == s.id);
    final level = g.commitmentLevel ?? 0;
    final next = (idx + 1 < scenarios.length && g.stars >= 1)
        ? scenarios[idx + 1]
        : null;
    return Scaffold(
      appBar: AppBar(
          title: const Text('Call result'), automaticallyImplyLeading: false),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(child: Stars(g.stars, size: 44)),
        const SizedBox(height: 8),
        Center(
          child: Text(levelNames[level],
              style:
                  const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 4),
        Center(child: Text(g.endReason ?? '', textAlign: TextAlign.center)),
        const SizedBox(height: 4),
        Center(
            child:
                Text('Target: ${levelNames[s.target]}  |  Score: ${g.score}')),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: ink.withAlpha(40)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              BalanceBeam(value: g.problemValue, cost: s.cost),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  g.problemValue >= s.cost
                      ? 'The problem outweighed the cost.'
                      : 'The cost still outweighed the problem.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: ink.withAlpha(190),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(children: [
              _row('Problems found',
                  '${g.discovered.length} / ${s.problems.length}'),
              _row('Explicit needs', '${g.explicit.length}'),
              _row('Benefits given', '${g.benefitGiven.length}'),
              _row('Objections', '${g.objections}'),
              _row('Price worries', '${g.priceConcerns}'),
              _row('Hard closes', '${g.hardCloses}'),
              _row('Final trust', '${g.trust}'),
              _row('Moves used', '${s.turns - g.turnsLeft} / ${s.turns}'),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        const Text('What to improve',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        for (final t in g.tips)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.arrow_right, size: 20),
              Expanded(child: Text(t)),
            ]),
          ),
        const SizedBox(height: 20),
        if (next != null)
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: ink, padding: const EdgeInsets.all(14)),
            onPressed: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => PlanScreen(next))),
            child: Text('Next: ${next.title}'),
          ),
        const SizedBox(height: 8),
        OutlinedButton(
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(14)),
          onPressed: () => Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => PlanScreen(s))),
          child: const Text('Replay this level'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
          child: const Text('Back to levels'),
        ),
      ]),
    );
  }

  Widget _row(String a, String b) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Expanded(child: Text(a)),
          Text(b, style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );
}
