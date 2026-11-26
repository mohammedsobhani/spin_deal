import 'package:flutter/material.dart';
import '../models.dart';
import '../theme.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guide')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _card('How a call works',
            'Plan, then open, investigate, demonstrate, and commit. Each move uses one of your limited moves. Keep the beam tipping toward the problem: when the problem outweighs the cost, the customer will act.'),
        _card('SPIN questions', null, rows: const [
          ('Situation', Cat.situation, 'Facts and background. Needed, but each one costs patience.'),
          ('Problem', Cat.problem, 'Difficulties and dissatisfactions. Reveals Implied Needs.'),
          ('Implication', Cat.implication, 'Consequences. Makes the problem bigger. These are the "sad" questions.'),
          ('Need-payoff', Cat.needPayoff, 'Value of solving it. The "happy" ones. Customer states the benefit.'),
        ]),
        _card('Pitch statements', null, rows: const [
          ('Feature', Cat.pitch, 'A fact. Raises price worries in big sales.'),
          ('Advantage', Cat.pitch, 'How it helps in general. Triggers objections before the need is built.'),
          ('Benefit', Cat.pitch, 'Meets an Explicit Need the customer already stated. Strongest.'),
        ]),
        _card('Getting a commitment',
            'Check concerns, summarize the benefits, then propose the highest realistic next step. Pushy closing tricks lose large sales.'),
        _card('Learning rules (1-3-Q-S)',
            'One behavior at a time. Try it three times before judging it. Quantity before quality. Practice in safe situations (Level 1 is your sandbox).'),
        _card('Tips',
            'Do your homework in planning to need fewer Situation questions. Do not ask Need-payoff questions before a problem is big. Vary your opening between calls.'),
      ]),
    );
  }

  Widget _card(String title, String? body, {List<(String, Cat, String)>? rows}) => Card(
        elevation: 0,
        color: Colors.white,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            if (body != null) Text(body),
            if (rows != null)
              for (final r in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.only(top: 6, right: 8),
                      decoration: BoxDecoration(color: catColor(r.$2), shape: BoxShape.circle),
                    ),
                    Expanded(
                      child: Text.rich(TextSpan(children: [
                        TextSpan(text: '${r.$1}: ', style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: r.$3),
                      ])),
                    ),
                  ]),
                ),
          ]),
        ),
      );
}
