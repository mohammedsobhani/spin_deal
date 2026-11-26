enum Cat { opening, situation, problem, implication, needPayoff, pitch, close }

const levelNames = [
  'No commitment',
  'Another meeting',
  'Product demo',
  'Trial / pilot',
  'Contract signed',
];

/// One askable line: what you say, what the customer answers, and a value
/// (severity gained for Implication questions).
class Line {
  final String id, text, reply;
  final int value;
  const Line(this.id, this.text, this.reply, [this.value = 0]);
}

class ProblemDef {
  final String id, name;
  final int base;
  final Line q;
  final List<Line> imps, pays;
  final String feature, advantage, benefit, benefitReply;
  const ProblemDef({
    required this.id,
    required this.name,
    required this.base,
    required this.q,
    required this.imps,
    required this.pays,
    required this.feature,
    required this.advantage,
    required this.benefit,
    required this.benefitReply,
  });
}

/// A question about something that is NOT a problem for this customer.
class Decoy {
  final String name;
  final Line q;
  const Decoy(this.name, this.q);
}

class Scenario {
  final String id, title, customer, role, product, blurb;
  final String concern, concernAnswer, dump;
  final int cost, explicitAt, turns, patience, target;
  final bool practice, decisionMaker;
  final List<Line> situation;
  final List<ProblemDef> problems;
  final List<Decoy> decoys;

  const Scenario({
    required this.id,
    required this.title,
    required this.customer,
    required this.role,
    required this.product,
    required this.blurb,
    required this.concern,
    required this.concernAnswer,
    required this.dump,
    required this.cost,
    required this.explicitAt,
    required this.turns,
    required this.target,
    required this.situation,
    required this.problems,
    required this.decoys,
    this.patience = 100,
    this.practice = false,
    this.decisionMaker = false,
  });

  bool get small => cost < 40;
  bool get large => cost >= 70;
  String get size => small ? 'Small sale' : (large ? 'Major sale' : 'Medium sale');
}
