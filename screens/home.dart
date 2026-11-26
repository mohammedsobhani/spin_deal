import 'package:flutter/material.dart';
import '../data.dart';
import '../progress.dart';
import '../theme.dart';
import '../widgets.dart';
import 'guide.dart';
import 'plan.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Progress.i,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: const Text('SPIN Deal',
              style: TextStyle(fontWeight: FontWeight.w800)),
          actions: [
            TextButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const GuideScreen())),
              icon: const Icon(Icons.menu_book_outlined),
              label: const Text('Guide'),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(
              'Win big sales by asking, not pitching.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const Text(
                'Grow the customer\'s problem until the cost looks small.'),
            const SizedBox(height: 16),
            const _CampaignBalance(),
            const SizedBox(height: 16),
            for (var i = 0; i < scenarios.length; i++) _LevelCard(index: i),
          ],
        ),
      ),
    );
  }
}

class _CampaignBalance extends StatelessWidget {
  const _CampaignBalance();

  @override
  Widget build(BuildContext context) {
    final earned = scenarios.fold<int>(
      0,
      (total, s) => total + (Progress.i.stars[s.id] ?? 0),
    );
    final discovered = (earned / (scenarios.length * 3) * 100).round();
    return Card(
      elevation: 0,
      color: ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Campaign balance',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$earned / ${scenarios.length * 3} stars collected',
                    style: TextStyle(color: Colors.white.withAlpha(210)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: CircularProgressIndicator(
                      value: discovered / 100,
                      strokeWidth: 7,
                      color: const Color(0xFFFFC85A),
                      backgroundColor: Colors.white.withAlpha(35),
                    ),
                  ),
                  Text(
                    '$discovered%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  final int index;
  const _LevelCard({required this.index});

  @override
  Widget build(BuildContext context) {
    final s = scenarios[index];
    final open = Progress.i.unlocked(index);
    final stars = Progress.i.stars[s.id] ?? 0;
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: ink.withAlpha(open ? 60 : 25)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: open
            ? () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => PlanScreen(s)))
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Opacity(
            opacity: open ? 1 : 0.5,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text('${index + 1}. ${s.title}',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                ),
                open ? Stars(stars) : const Icon(Icons.lock_outline),
              ]),
              const SizedBox(height: 4),
              Text('${s.size}  |  sell: ${s.product}',
                  style: TextStyle(color: ink.withAlpha(170), fontSize: 13)),
              const SizedBox(height: 8),
              Text(s.blurb),
              if (s.practice)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                      'Practice level: coach tips on, no fail from lost patience.',
                      style:
                          TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
