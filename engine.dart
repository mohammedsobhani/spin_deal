import 'package:flutter/foundation.dart';
import 'models.dart';

class Msg {
  final String who; // you | cust | coach
  final String text;
  const Msg(this.who, this.text);
}

class Opening {
  final String id, text, reply;
  const Opening(this.id, this.text, this.reply);
}

const openings = [
  Opening('consent',
      "Good morning. I'd like to understand how things work for you. Is it OK if I ask a few questions first?",
      'Sure, go ahead. I have a few minutes.'),
  Opening('chat',
      'Nice office! Is that a trophy on the shelf? Tell me about your weekend.',
      'Ha, thanks. Anyway, what can I do for you?'),
  Opening('benefit',
      'We help businesses like yours cut costs and save time. Let me tell you how.',
      'Hmm, sounds interesting. What does it cost?'),
];

const hardCloseLines = [
  'So shall I put you down for delivery on Tuesday? (assumptive close)',
  'Would you prefer to pay monthly or all at once? (alternative close)',
  'The price goes up next week, so you should decide today. (last-chance close)',
];

enum Stage { prelim, invest, demo, commit }

class GameState extends ChangeNotifier {
  final Scenario s;
  final String? lastOpening;
  final Set<String> hypotheses;

  int patience;
  int turnsLeft;
  int trust = 50;
  int objections = 0;
  int priceConcerns = 0;
  int hardCloses = 0;
  int gloom = 0;
  int sponsor = 0;
  int sCount = 0;
  int overreach = 0;
  int homeworkHits = 0;
  bool consent = false;
  bool checked = false;
  bool summarized = false;
  bool pitched = false;
  bool finished = false;
  String? openingId;
  String? endReason;
  int? commitmentLevel;

  final Set<String> used = {};
  final Set<String> discovered = {};
  final Set<String> explicit = {};
  final Set<String> benefitGiven = {};
  final Map<String, int> severity = {};
  final List<Msg> log = [];

  GameState(this.s, this.hypotheses, {this.lastOpening})
      : patience = s.patience,
        turnsLeft = s.turns {
    homeworkHits = hypotheses.where((h) => s.problems.any((p) => p.id == h)).length;
    _say('coach', 'Call with ${s.customer} started. You have ${s.turns} moves.');
    for (var i = 0; i < homeworkHits && i < s.situation.length; i++) {
      final l = s.situation[i];
      used.add(l.id);
      _say('coach', 'Research note from your planning: ${l.reply}');
    }
  }

  // ───────────── derived values ─────────────
  int get problemValue =>
      discovered.fold<int>(0, (a, id) => a + (severity[id] ?? 0));

  Stage get stage {
    if (openingId == null) return Stage.prelim;
    if (checked || summarized) return Stage.commit;
    if (pitched) return Stage.demo;
    return Stage.invest;
  }

  /// Highest commitment the customer can realistically give right now.
  int get realistic {
    final r = problemValue / s.cost;
    var lv = discovered.isEmpty ? 0 : 1;
    final needsExplicit = !s.small;
    final hasExplicit = !needsExplicit || explicit.isNotEmpty;
    if (r >= 0.8 && hasExplicit) lv = 2;
    if (r >= 1.0 && trust >= 45 && hasExplicit) lv = 3;
    final needSponsor = !s.small && !s.decisionMaker;
    final bigEnough = s.small ||
        (explicit.length >= 2 && (!needSponsor || sponsor >= 2) && summarized);
    if (r >= 1.3 && trust >= 55 && bigEnough) lv = 4;
    return lv;
  }

  int get score {
    final v = (commitmentLevel ?? 0) * 250 +
        trust * 2 +
        patience +
        explicit.length * 40 +
        (checked ? 25 : 0) +
        (summarized ? 25 : 0) -
        objections * 30 -
        hardCloses * 60 -
        priceConcerns * 10;
    return v < 0 ? 0 : v;
  }

  int get stars {
    final l = commitmentLevel ?? 0;
    if (l == 0) return 0;
    if (l < s.target) return 1;
    return (objections <= 1 && trust >= 60 && hardCloses == 0) ? 3 : 2;
  }

  List<String> get tips {
    final t = <String>[];
    if (hardCloses > 0 && !s.small) {
      t.add('Closing tricks hurt large sales. Check concerns, summarize benefits, then propose a next step.');
    }
    if (objections > 1) {
      t.add('Objections mostly come from offering solutions too early. Build the need (Implication, then Need-payoff) before you give a Benefit.');
    }
    if (priceConcerns > 0) {
      t.add('Feature talk raised price worries. In big sales, let Benefits carry the pitch.');
    }
    if (sCount > 3) {
      t.add('Too many Situation questions. Plan before the call so you need fewer.');
    }
    if (explicit.isEmpty && !s.small) {
      t.add('You never got an Explicit Need. Develop a problem until it is big, then ask a Need-payoff question.');
    }
    if (discovered.length < s.problems.length) {
      t.add('You left problems undiscovered. Pre-call planning and Problem questions find them.');
    }
    if (!checked) t.add('Check for remaining concerns before proposing.');
    if (!summarized && !s.small) t.add('Summarize the benefits before you propose a next step.');
    if ((commitmentLevel ?? 0) == 0 && realistic >= 1) {
      t.add('You never obtained a commitment. Ask for a realistic next step.');
    }
    if (t.isEmpty) t.add('Strong call. Replay for three stars or try the next level.');
    return t;
  }

  // ───────────── helpers ─────────────
  void _say(String who, String text) => log.add(Msg(who, text));
  int _cl(int v) => v < 0 ? 0 : (v > 100 ? 100 : v);

  void _end(int level, String reason) {
    finished = true;
    commitmentLevel = level;
    endReason = reason;
  }

  /// Spend one move and apply trust/patience changes.
  void _move({int t = 0, int p = 0}) {
    trust = _cl(trust + t);
    patience = _cl(patience + p);
    turnsLeft--;
    if (!finished) {
      if (s.practice && patience < 10) patience = 10;
      if (!s.practice && patience <= 0) {
        _end(0, '${s.customer} ran out of patience and ended the call.');
      } else if (turnsLeft <= 0) {
        _end(0, 'The call ran out of time without a commitment.');
      }
    }
    notifyListeners();
  }

  bool get _blocked => finished;

  // ───────────── moves ─────────────
  void open(Opening o) {
    if (_blocked || openingId != null) return;
    openingId = o.id;
    _say('you', o.text);
    var t = 0, p = 0;
    String c;
    if (o.id == 'consent') {
      consent = true;
      t = 6;
      p = -1;
      c = 'Good opening: who you are, why you are here, and permission to ask questions.';
    } else if (o.id == 'chat') {
      p = -8;
      t = s.small ? 3 : 0;
      c = s.small
          ? 'Small talk can help a small sale. Keep it short.'
          : 'Pleasantries burn time. In larger sales, get to business quickly.';
    } else if (s.small) {
      t = 3;
      c = 'An opening benefit statement can work in a small sale.';
    } else {
      t = -2;
      p = -6;
      c = 'An opening benefit pulls you into product and price talk before you have built any need.';
    }
    if (lastOpening == o.id) {
      t -= 4;
      c += ' You used this same opening last call. Repeating an opening sounds mechanical.';
    }
    _say('cust', o.reply);
    _say('coach', c);
    _move(t: t, p: p);
  }

  void askSituation(Line l) {
    if (_blocked || used.contains(l.id)) return;
    used.add(l.id);
    sCount++;
    var p = sCount <= 2 ? -3 : -7;
    var t = 0;
    var c = 'Situation questions are needed, but each one costs patience. Planning lets you ask fewer.';
    if (!consent && sCount == 1) {
      p -= 4;
      c = 'You never asked permission to question, so ${s.customer} is irritated.';
    }
    if (sCount > 4) {
      t = -3;
      c = 'Too many Situation questions are boring the customer. Move to Problem questions.';
    }
    _say('you', l.text);
    _say('cust', l.reply);
    _say('coach', c);
    _move(t: t, p: p);
  }

  void askProblem(ProblemDef pd) {
    if (_blocked || discovered.contains(pd.id)) return;
    discovered.add(pd.id);
    severity[pd.id] = pd.base;
    final informed = hypotheses.contains(pd.id);
    _say('you', pd.q.text);
    _say('cust', pd.q.reply);
    _say(
        'coach',
        informed
            ? 'Your pre-call planning paid off: you asked about a problem you expected.'
            : 'You found an Implied Need (a problem). In a big sale it is only raw material. Grow it with Implication questions.');
    _move(t: informed ? 5 : 2, p: -1);
  }

  void askDecoy(Decoy d) {
    if (_blocked || used.contains(d.q.id)) return;
    used.add(d.q.id);
    _say('you', d.q.text);
    _say('cust', d.q.reply);
    _say('coach', 'No problem there, so that move was wasted. Plan likely problems before the call.');
    _move(t: -2, p: -5);
  }

  void askImplication(ProblemDef pd, Line l) {
    if (_blocked || used.contains(l.id) || !discovered.contains(pd.id)) return;
    used.add(l.id);
    final before = severity[pd.id] ?? 0;
    final after = before + l.value;
    severity[pd.id] = after;
    gloom++;
    var t = s.decisionMaker ? 3 : 1;
    var c = 'Implication question: the problem now feels bigger to the customer.';
    if (gloom > 3) {
      t -= 6;
      c = 'Too many "sad" questions in a row are depressing the customer. Switch to a Need-payoff question.';
    }
    if (before < s.explicitAt && after >= s.explicitAt) {
      c += ' This problem is now big enough. Ask a Need-payoff question.';
    }
    _say('you', l.text);
    _say('cust', l.reply);
    _say('coach', c);
    _move(t: t, p: -2);
  }

  void askPayoff(ProblemDef pd, Line l) {
    if (_blocked || used.contains(l.id) || !discovered.contains(pd.id)) return;
    used.add(l.id);
    gloom = 0;
    _say('you', l.text);
    final sev = severity[pd.id] ?? 0;
    if (s.small || sev >= s.explicitAt) {
      final fresh = explicit.add(pd.id);
      sponsor++;
      _say('cust', l.reply);
      _say(
          'coach',
          fresh
              ? 'Explicit Need! ${s.customer} stated what they want. A real Benefit is now possible, and they can sell this inside their company.'
              : 'The customer is describing the benefits themselves. That rehearses them to sell internally.');
      _move(t: fresh ? 8 : 4, p: 1);
    } else {
      _say('cust', 'It would be nice, but it is not a big enough issue right now.');
      _say('coach', 'Too early: the problem is not big enough yet. Build it with Implication questions first.');
      _move(t: -3, p: -4);
    }
  }

  void _feat(String text) {
    if (_blocked) return;
    pitched = true;
    _say('you', text);
    if (s.small) {
      _say('cust', 'OK, nice specs.');
      _say('coach', 'Features are neutral in small sales.');
      _move(t: 2);
    } else if (explicit.isEmpty) {
      priceConcerns++;
      _say('cust', 'That sounds expensive. What does all of that cost?');
      _say('coach', 'Features raise price sensitivity, especially early. On a pricey product that means price objections.');
      _move(t: -5, p: -2);
    } else {
      _say('cust', 'OK. Go on.');
      _say('coach', 'Late in the call Features are neutral, but a Benefit would be much stronger.');
      _move();
    }
  }

  void pitchFeature(ProblemDef pd) => _feat(pd.feature);
  void pitchDump() => _feat(s.dump);

  void _adv(ProblemDef pd, String text, {bool misfire = false}) {
    if (_blocked) return;
    pitched = true;
    _say('you', text);
    if (explicit.contains(pd.id)) {
      _say('cust', 'Yes, I follow.');
      _say('coach', 'Fine, but a Benefit tied to their stated need is stronger.');
      _move(t: 1);
    } else if (s.small) {
      severity[pd.id] = (severity[pd.id] ?? 0) + 8;
      _say('cust', 'Hmm, that does sound useful.');
      _say('coach', 'In a small sale, offering a solution right after a problem works.');
      _move(t: 6);
    } else {
      objections++;
      _say('cust',
          'Is it really worth this much money to fix ${pd.name.toLowerCase()}? We can live with it.');
      _say(
          'coach',
          misfire
              ? 'A Benefit needs an Explicit Need first. Without one it is only an Advantage, and it triggered an objection.'
              : 'An Advantage before the need is built creates an objection. Develop the problem first.');
      _move(t: -8, p: -2);
    }
  }

  void pitchAdvantage(ProblemDef pd) {
    if (_blocked || !discovered.contains(pd.id)) return;
    _adv(pd, pd.advantage);
  }

  void pitchBenefit(ProblemDef pd) {
    if (_blocked || !discovered.contains(pd.id) || benefitGiven.contains(pd.id)) return;
    if (!explicit.contains(pd.id)) {
      _adv(pd, pd.benefit, misfire: true);
      return;
    }
    benefitGiven.add(pd.id);
    pitched = true;
    _say('you', pd.benefit);
    _say('cust', pd.benefitReply);
    _say('coach', 'A true Benefit: it answers a need the customer stated. Strong approval.');
    _move(t: 10);
  }

  void checkConcerns() {
    if (_blocked) return;
    _say('you', 'Before we go further, is there anything else I should cover?');
    if (checked) {
      _say('cust', 'No, I think you have covered everything.');
      _say('coach', 'You already checked, so that move was wasted.');
      _move(p: -3);
      return;
    }
    checked = true;
    _say('cust', s.concern);
    _say('you', s.concernAnswer);
    _say('coach', 'Smart: you surfaced the concern yourself, so it stayed a simple question instead of becoming an objection.');
    _move(t: 6);
  }

  void summarize() {
    if (_blocked) return;
    if (summarized) {
      _say('you', 'To repeat what we covered...');
      _say('cust', 'Yes, you said that already.');
      _say('coach', 'Already summarized. Wasted move.');
      _move(p: -3);
      return;
    }
    summarized = true;
    final names = discovered
        .map((id) => s.problems.firstWhere((p) => p.id == id).name.toLowerCase())
        .toList();
    _say(
        'you',
        names.isEmpty
            ? 'Let me recap what we discussed.'
            : 'To recap: ${names.join(', ')}. You want to fix these.');
    _say('cust', 'Yes, that is a fair summary.');
    _say('coach', 'Summarizing the benefits pulls a long call together before the decision.');
    _move(t: 6);
  }

  void propose(int lv) {
    if (_blocked) return;
    _say('you', 'Then I suggest the next step: ${levelNames[lv]}.');
    if (!checked) {
      checked = true;
      objections++;
      _say('cust', s.concern);
      _say('you', s.concernAnswer);
      _say('coach', 'You proposed before checking concerns, so the concern surfaced as an objection. Check first next time.');
      _move(t: -8);
      return;
    }
    final r = realistic;
    if (lv > r) {
      overreach++;
      objections++;
      _say('cust', 'That is more than I am ready for right now.');
      _say('coach', 'Too high. Propose the highest REALISTIC commitment, one the customer is able to give.');
      _move(t: -10, p: -5);
    } else {
      _say('cust', lv == 4 ? 'All right, let us do it.' : 'That sounds like a sensible next step.');
      _say(
          'coach',
          lv < r
              ? 'Accepted, but you could have aimed for: ${levelNames[r]}.'
              : 'Perfect: the highest realistic commitment.');
      _end(lv, 'Agreed next step: ${levelNames[lv]}.');
      _move();
    }
  }

  void hardClose(String text) {
    if (_blocked) return;
    hardCloses++;
    _say('you', text);
    if (s.small) {
      if (problemValue / s.cost >= 0.8) {
        _say('cust', 'Fine, fine. I will take it.');
        _say('coach', 'Closing tricks can work on a small sale with an interested buyer.');
        _end(4, 'Quick close on a small sale.');
        _move();
      } else {
        _say('cust', 'Hold on, I have not decided.');
        _say('coach', 'Even in a small sale, closing before the need exists fails.');
        _move(t: -6, p: -4);
      }
      return;
    }
    objections++;
    final big = s.large;
    _say('cust', big
        ? 'Do not pressure me. I am not making a decision like this today.'
        : 'Slow down, I am not ready for that.');
    _say('coach', 'Closing tricks backfire on large decisions. Pressure lowers trust and later satisfaction.');
    if (hardCloses >= 2 && big) {
      _end(0, '${s.customer} asked you to leave after repeated pressure.');
      _move();
    } else {
      _move(t: big ? -20 : -10, p: big ? -15 : -8);
    }
  }
}
