import 'dart:math';
import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'balance_game.dart';

/// Pre-call planning. The book: list likely problems before the call so you
/// need fewer boring Situation questions.
class PlanScreen extends StatefulWidget {
  final Scenario s;
  const PlanScreen(this.s, {super.key});
  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  final picked = <String>{};
  late final List<MapEntry<String, String>> cands;

  @override
  void initState() {
    super.initState();
    final s = widget.s;
    cands = [
      for (final p in s.problems) MapEntry(p.id, p.name),
      for (final d in s.decoys) MapEntry(d.q.id, d.name),
    ]..shuffle(Random(s.id.hashCode));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    return Scaffold(
      appBar: AppBar(title: Text('Plan: ${s.title}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          elevation: 0,
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${s.customer}, ${s.role}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('You sell: ${s.product}'),
              Text('Size: ${s.size}  |  Moves: ${s.turns}'),
              const SizedBox(height: 8),
              Text(s.blurb),
            ]),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: ink.withAlpha(40)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
            child: Column(
              children: [
                Text(
                  'Your starting balance',
                  style: TextStyle(
                    color: ink.withAlpha(190),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                BalanceBeam(value: 0, cost: s.cost),
                Text(
                  'Discover the problem and build its value above the cost.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: ink.withAlpha(170)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Pre-call planning',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text(
            'Pick up to 3 problems this customer may have. Good guesses give free research notes and trust. Wrong guesses cost nothing, but they do not help.'),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in cands)
            FilterChip(
              label: Text(c.value),
              selected: picked.contains(c.key),
              onSelected: (v) => setState(() {
                if (v && picked.length < 3) {
                  picked.add(c.key);
                } else if (!v) {
                  picked.remove(c.key);
                }
              }),
            ),
        ]),
        const SizedBox(height: 24),
        FilledButton.icon(
          style: FilledButton.styleFrom(
              backgroundColor: ink, padding: const EdgeInsets.all(16)),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => BalanceGameScreen(s, Set<String>.from(picked)),
              ),
            );
          },
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Start the game'),
        ),
      ]),
    );
  }
}
