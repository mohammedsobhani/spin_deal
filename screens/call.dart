import 'package:flutter/material.dart';
import '../engine.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'result.dart';

class CallScreen extends StatefulWidget {
  final GameState g;
  const CallScreen(this.g, {super.key});
  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  Cat cat = Cat.opening;
  bool coachOn = false;
  bool navigated = false;
  final scroll = ScrollController();

  GameState get g => widget.g;

  @override
  void initState() {
    super.initState();
    coachOn = g.s.practice;
    g.addListener(_onChange);
  }

  @override
  void dispose() {
    g.removeListener(_onChange);
    scroll.dispose();
    super.dispose();
  }

  void _onChange() {
    if (g.finished && !navigated) {
      navigated = true;
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => ResultScreen(g)));
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  void _act(VoidCallback f) {
    f();
    if (g.openingId != null && cat == Cat.opening) {
      setState(() => cat = Cat.situation);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: g,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(g.s.title),
          actions: [
            const Text('Coach'),
            Switch(value: coachOn, onChanged: (v) => setState(() => coachOn = v)),
          ],
        ),
        body: SafeArea(
          child: Column(children: [
            _header(),
            _meters(),
            Expanded(flex: 5, child: _chat()),
            _palette(),
            Expanded(flex: 5, child: ListView(children: _options())),
          ]),
        ),
      ),
    );
  }

  // ───────── header: customer + call stages ─────────
  Widget _header() {
    const labels = ['Open', 'Investigate', 'Demonstrate', 'Commit'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Text('${g.s.customer}, ${g.s.role}',
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          Text('Moves left: ${g.turnsLeft}'),
        ]),
        const SizedBox(height: 4),
        Row(children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(right: 4),
                padding: const EdgeInsets.symmetric(vertical: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: g.stage.index == i ? ink : ink.withAlpha(18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(labels[i],
                    style: TextStyle(
                        fontSize: 11,
                        color: g.stage.index == i ? Colors.white : ink)),
              ),
            ),
        ]),
      ]),
    );
  }

  // ───────── meters ─────────
  Widget _meters() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        BalanceBeam(value: g.problemValue, cost: g.s.cost),
        const SizedBox(width: 12),
        Expanded(
          child: Column(children: [
            Meter('Trust', g.trust, const Color(0xFF2F6FED)),
            Meter('Patience', g.patience, const Color(0xFFD98A0B)),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Needs stated: ${g.explicit.length}  |  Objections: ${g.objections}',
                style: const TextStyle(fontSize: 11),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  // ───────── chat ─────────
  Widget _chat() {
    final msgs = g.log.where((m) => coachOn || m.who != 'coach').toList();
    return ListView.builder(
      controller: scroll,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      itemCount: msgs.length,
      itemBuilder: (_, i) => _bubble(msgs[i]),
    );
  }

  Widget _bubble(Msg m) {
    final you = m.who == 'you';
    final coach = m.who == 'coach';
    final bg = coach
        ? const Color(0xFFFFF3CF)
        : (you ? ink : Colors.white);
    final fg = you ? Colors.white : ink;
    return Align(
      alignment: coach
          ? Alignment.center
          : (you ? Alignment.centerRight : Alignment.centerLeft),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: coach ? null : Border.all(color: ink.withAlpha(40)),
        ),
        child: coach
            ? Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.lightbulb_outline, size: 16),
                const SizedBox(width: 6),
                Flexible(child: Text(m.text, style: const TextStyle(fontSize: 12.5))),
              ])
            : Text(m.text, style: TextStyle(color: fg)),
      ),
    );
  }

  // ───────── palette ─────────
  Widget _palette() {
    final started = g.openingId != null;
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final c in Cat.values)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(catLabel(c)),
                selected: cat == c,
                selectedColor: catColor(c).withAlpha(60),
                side: BorderSide(color: catColor(c)),
                onSelected: (c == Cat.opening ? !started : started)
                    ? (_) => setState(() => cat = c)
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  // ───────── options ─────────
  Widget _opt(String text, VoidCallback f, {String? tag, Color? color}) {
    final c = color ?? catColor(cat);
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: c.withAlpha(110)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: g.finished ? null : () => _act(f),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (tag != null)
              Text(tag,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c)),
            Text(text),
          ]),
        ),
      ),
    );
  }

  Widget _hint(String text) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, style: TextStyle(color: ink.withAlpha(170))),
      );

  List<Widget> _options() {
    final s = g.s;
    if (g.finished) return [_hint('The call has ended.')];
    if (g.openingId == null && cat != Cat.opening) {
      return [_hint('Start with an opening.')];
    }
    final out = <Widget>[];
    switch (cat) {
      case Cat.opening:
        for (final o in openings) {
          out.add(_opt(o.text, () => g.open(o)));
        }
      case Cat.situation:
        for (final l in s.situation) {
          if (!g.used.contains(l.id)) out.add(_opt(l.text, () => g.askSituation(l)));
        }
        if (out.isEmpty) out.add(_hint('No Situation questions left.'));
      case Cat.problem:
        final items = <MapEntry<String, VoidCallback>>[];
        for (final p in s.problems) {
          if (!g.discovered.contains(p.id)) {
            items.add(MapEntry(p.q.text, () => g.askProblem(p)));
          }
        }
        for (final d in s.decoys) {
          if (!g.used.contains(d.q.id)) {
            items.add(MapEntry(d.q.text, () => g.askDecoy(d)));
          }
        }
        items.sort((a, b) => a.key.compareTo(b.key));
        for (final e in items) {
          out.add(_opt(e.key, e.value));
        }
        if (out.isEmpty) out.add(_hint('No Problem questions left.'));
      case Cat.implication:
        for (final p in s.problems) {
          if (!g.discovered.contains(p.id)) continue;
          for (final l in p.imps) {
            if (!g.used.contains(l.id)) {
              out.add(_opt(l.text, () => g.askImplication(p, l), tag: p.name));
            }
          }
        }
        if (out.isEmpty) {
          out.add(_hint('Find a problem first, or you have used every Implication question.'));
        }
      case Cat.needPayoff:
        for (final p in s.problems) {
          if (!g.discovered.contains(p.id)) continue;
          for (final l in p.pays) {
            if (!g.used.contains(l.id)) {
              out.add(_opt(l.text, () => g.askPayoff(p, l), tag: p.name));
            }
          }
        }
        if (out.isEmpty) {
          out.add(_hint('Find a problem first, or you have used every Need-payoff question.'));
        }
      case Cat.pitch:
        out.add(_opt(s.dump, g.pitchDump, tag: 'Feature list'));
        for (final p in s.problems) {
          if (!g.discovered.contains(p.id)) continue;
          out.add(_opt(p.feature, () => g.pitchFeature(p), tag: 'Feature: ${p.name}'));
          out.add(_opt(p.advantage, () => g.pitchAdvantage(p), tag: 'Advantage: ${p.name}'));
          if (!g.benefitGiven.contains(p.id)) {
            out.add(_opt(p.benefit, () => g.pitchBenefit(p), tag: 'Benefit: ${p.name}'));
          }
        }
      case Cat.close:
        out.add(_opt('Before we go further, is there anything else I should cover?',
            g.checkConcerns,
            tag: 'Check concerns'));
        out.add(_opt('Let me recap the benefits we discussed.', g.summarize,
            tag: 'Summarize'));
        for (var lv = 1; lv <= 4; lv++) {
          out.add(_opt('I suggest the next step: ${levelNames[lv]}.', () => g.propose(lv),
              tag: 'Propose'));
        }
        for (final t in hardCloseLines) {
          out.add(_opt(t, () => g.hardClose(t), tag: 'Push', color: const Color(0xFF8A2A2A)));
        }
    }
    return out;
  }
}
