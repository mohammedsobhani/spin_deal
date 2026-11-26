import 'models.dart';

final scenarios = <Scenario>[
  // ───────────────────────── Level 1: small sale, practice ─────────────────────────
  const Scenario(
    id: 'cafe',
    title: 'Corner Café',
    customer: 'Rina',
    role: 'Owner',
    product: 'ProGrind espresso grinder',
    blurb:
        'A small, one-call sale. Learn the basics: ask about problems, grow them a little, then let her tell you the benefits.',
    cost: 25,
    explicitAt: 15,
    turns: 12,
    target: 3,
    practice: true,
    decisionMaker: true,
    concern: 'Just one thing: what if it breaks? Who repairs it?',
    concernAnswer: 'Our technician visits within 48 hours, and repairs are covered for two years.',
    dump:
        'It has 40 grind settings, a 1.5 g/s motor, steel burrs, a dosing timer, a quiet mode, and a four-year warranty.',
    situation: [
      Line('s1', 'How many cups do you serve on a busy day?', 'Around 200 on weekdays, more on weekends.'),
      Line('s2', 'What grinder are you using now?', 'An old dial grinder, about six years old.'),
      Line('s3', 'How many baristas work the bar?', 'Three per shift.'),
    ],
    problems: [
      ProblemDef(
        id: 'inconsistent',
        name: 'Inconsistent grind',
        base: 15,
        q: Line('p1', 'Are you happy with the consistency of your shots?',
            'Not always. Some come out bitter, some weak.'),
        imps: [
          Line('i1a', 'How often do customers send a drink back because of that?',
              'Maybe five or six a day.', 10),
          Line('i1b', 'What does a wasted shot cost you during the morning rush?',
              'Beans, milk, and the queue stalls. It adds up.', 10),
        ],
        pays: [
          Line('n1a', 'How would steadier shots help your café?',
              'Fewer complaints and less waste.'),
          Line('n1b', 'Would that matter during the morning rush?',
              'Definitely. That is when it hurts most.'),
        ],
        feature: 'It has 40 grind settings with micro-adjust.',
        advantage: 'Micro-adjust lets you fine-tune the grind to keep shots consistent.',
        benefit:
            'You said steadier shots would cut waste and returns. The dosing control on this grinder gives you exactly that.',
        benefitReply: 'Yes, that is exactly what I need.',
      ),
      ProblemDef(
        id: 'slow',
        name: 'Slow grinding at rush hour',
        base: 15,
        q: Line('p2', 'Does the grinder keep up when the queue builds?',
            'Honestly, it slows us down when there is a line.'),
        imps: [
          Line('i2a', 'What happens to the line when it slows down?',
              'People leave. I have watched them walk out.', 10),
          Line('i2b', 'How many sales do you think that loses each week?',
              'A few hundred in lost sales, probably.', 12),
        ],
        pays: [
          Line('n2a', 'How much would a faster grinder help your mornings?',
              'I could serve more people before nine.'),
          Line('n2b', 'Would that change your daily takings?',
              'It would. Mornings are my biggest earner.'),
        ],
        feature: 'The motor grinds 1.5 grams per second.',
        advantage: 'A faster motor lets your baristas keep pace with the queue.',
        benefit:
            'You want to serve more people before nine. This grinder\'s speed lets you do that.',
        benefitReply: 'That would be a real difference.',
      ),
    ],
    decoys: [
      Decoy('Noisy machine', Line('d1', 'Is the noise bothering your customers?', 'Not really, people like the buzz.')),
      Decoy('Bean storage', Line('d2', 'Do you have trouble storing beans?', 'No, storage is fine.')),
    ],
  ),

  // ───────────────────────── Level 2: medium sale ─────────────────────────
  const Scenario(
    id: 'print',
    title: 'Print Shop',
    customer: 'Karim',
    role: 'Shop manager',
    product: 'X2 digital press',
    blurb:
        'A bigger decision, and Karim cannot sign alone. Offering solutions too early starts to cause objections.',
    cost: 55,
    explicitAt: 35,
    turns: 16,
    target: 3,
    decisionMaker: false,
    concern: 'Wait. What happens to our two old presses if we buy this?',
    concernAnswer: 'We offer a trade-in, so your old presses offset part of the cost.',
    dump:
        'The X2 has direct file loading, inline color calibration, a touchscreen, dual trays, duplex printing, and remote diagnostics.',
    situation: [
      Line('s1', 'How many jobs does the shop print per week?', 'About 120 jobs, mostly flyers and booklets.'),
      Line('s2', 'What presses do you run now?', 'Two older offset presses.'),
      Line('s3', 'Who operates them?', 'Two skilled operators.'),
    ],
    problems: [
      ProblemDef(
        id: 'setup',
        name: 'Long setup time',
        base: 12,
        q: Line('p1', 'How long does it take to set up a short-run job?',
            'About 90 minutes, even for 200 copies.'),
        imps: [
          Line('i1a', 'What does that do to your same-day orders?', 'We turn many away.', 14),
          Line('i1b', 'How much work do you lose each month because of it?',
              'Maybe 15 jobs, around 3,000 in revenue.', 16),
          Line('i1c', 'Does it put pressure on your operators?', 'Overtime is constant.', 10),
        ],
        pays: [
          Line('n1a', 'How valuable would same-day turnaround be?', 'It would win us the rush-job clients.'),
          Line('n1b', 'What else would faster setup free up?', 'My operators could take bigger runs.'),
        ],
        feature: 'The X2 loads files directly, with no plate-making.',
        advantage: 'No plates means setup is nearly instant.',
        benefit:
            'You want same-day turnaround. Direct file loading cuts setup from hours to minutes.',
        benefitReply: 'That would change our rush-job business.',
      ),
      ProblemDef(
        id: 'waste',
        name: 'Paper waste and reprints',
        base: 12,
        q: Line('p2', 'How much paper do you throw away calibrating each job?',
            'Too much, probably 10% of every run.'),
        imps: [
          Line('i2a', 'What does that cost over a year?', 'Several thousand in paper alone.', 14),
          Line('i2b', 'Do colors ever differ between runs?', 'Sometimes, and then we reprint.', 16),
          Line('i2c', 'How does a reprint affect your deadlines?', 'It pushes everything back.', 10),
        ],
        pays: [
          Line('n2a', 'How would stable color help?', 'Fewer reprints and happier clients.'),
          Line('n2b', 'Would that reduce your paper bill?', 'Yes, noticeably.'),
        ],
        feature: 'It has automatic color calibration with an inline sensor.',
        advantage: 'Inline calibration keeps colors consistent across runs.',
        benefit:
            'You want fewer reprints. Inline calibration gives you matching colors every time.',
        benefitReply: 'Reprints are my biggest headache. Yes.',
      ),
      ProblemDef(
        id: 'staff',
        name: 'Operator shortage',
        base: 10,
        q: Line('p3', 'How easy is it to find trained operators?', 'Very hard. One just left.'),
        imps: [
          Line('i3a', 'What happens to production when an operator is out?', 'The press sits idle.', 14),
          Line('i3b', 'How long does it take to train a replacement?', 'Four months, minimum.', 14),
          Line('i3c', 'What does idle press time cost you?', 'Over 500 a day.', 12),
        ],
        pays: [
          Line('n3a', 'How helpful would an easier-to-run press be?', 'I could use junior staff.'),
          Line('n3b', 'Would that give you more scheduling flexibility?', 'Absolutely.'),
        ],
        feature: 'It has a touchscreen with guided job workflows.',
        advantage: 'Guided workflows let new staff run jobs without long training.',
        benefit:
            'You want to use junior staff. Guided workflows get a new operator productive in days.',
        benefitReply: 'That would solve my hiring problem.',
      ),
    ],
    decoys: [
      Decoy('Binding quality', Line('d1', 'Are you unhappy with your binding work?', 'No, binding is fine.')),
      Decoy('Shop location', Line('d2', 'Is your location a problem for deliveries?', 'No, we are central.')),
    ],
  ),

  // ───────────────────────── Level 3: major sale ─────────────────────────
  const Scenario(
    id: 'clinic',
    title: 'City Clinic',
    customer: 'Dr. Farhana',
    role: 'Medical director',
    product: 'CareRecords patient system',
    blurb:
        'A major sale to the decision-maker. Needs are rational and the risk is public. Implication questions are your main weapon.',
    cost: 85,
    explicitAt: 50,
    turns: 22,
    target: 3,
    decisionMaker: true,
    concern: 'One more thing. How do you protect patient data and privacy?',
    concernAnswer: 'Data is encrypted, and role-based access logs every record view.',
    dump:
        'CareRecords includes billing, lab, pharmacy, scheduling, analytics, a patient portal, cloud backup, and mobile apps.',
    situation: [
      Line('s1', 'How many patients does the clinic see daily?', 'About 150 outpatients.'),
      Line('s2', 'How are records kept now?', 'Paper files plus a basic spreadsheet.'),
      Line('s3', 'How many staff handle records?', 'Six clerks and nurses share the work.'),
      Line('s4', 'Do you run more than one branch?', 'Three branches, all separate.'),
    ],
    problems: [
      ProblemDef(
        id: 'lookup',
        name: 'Slow record lookup',
        base: 12,
        q: Line('p1', 'How easy is it to find a patient\'s history during a visit?',
            'Not easy. Nurses hunt through files.'),
        imps: [
          Line('i1a', 'How long does a search take on average?', 'Often ten minutes.', 16),
          Line('i1b', 'What does that do to waiting times?', 'Queues run past two hours.', 18),
          Line('i1c', 'How do patients react to long waits?', 'Complaints, and some switch clinics.', 16),
        ],
        pays: [
          Line('n1a', 'How valuable would instant record access be?', 'It would transform the visit flow.'),
          Line('n1b', 'How would shorter waits help patient retention?', 'We would keep patients and get referrals.'),
        ],
        feature: 'You can search by name, ID, or phone with instant results.',
        advantage: 'Instant search means nurses never hunt through files.',
        benefit:
            'You want shorter waits and fewer lost patients. Instant lookup gives you both.',
        benefitReply: 'That is exactly the outcome I want.',
      ),
      ProblemDef(
        id: 'errors',
        name: 'Medication risk',
        base: 12,
        q: Line('p2', 'Do handwriting or missing notes ever cause mistakes?',
            'It has happened. Near misses at least.'),
        imps: [
          Line('i2a', 'What could a missed allergy note lead to?', 'Serious harm, and liability.', 20),
          Line('i2b', 'How does that affect staff confidence?', 'Everyone double-checks, which slows us.', 14),
          Line('i2c', 'What would a serious incident do to the clinic\'s reputation?', 'It could be devastating.', 18),
        ],
        pays: [
          Line('n2a', 'How important is it to remove that risk?', 'It is my top priority.'),
          Line('n2b', 'How would safer records help your staff?', 'They would trust the data and work faster.'),
        ],
        feature: 'It has allergy alerts and prescription checks.',
        advantage: 'Automatic alerts catch allergies before a prescription is issued.',
        benefit:
            'You want to remove medication risk. Allergy alerts catch the danger before it reaches a patient.',
        benefitReply: 'Yes. That is what I am looking for.',
      ),
      ProblemDef(
        id: 'branches',
        name: 'Disconnected branches',
        base: 10,
        q: Line('p3', 'How do your three branches share patient information?',
            'They do not. Patients repeat everything.'),
        imps: [
          Line('i3a', 'What happens when a patient visits a different branch?', 'We start from scratch.', 14),
          Line('i3b', 'Does that lead to repeated tests?', 'Yes, and patients pay twice.', 16),
          Line('i3c', 'What does that cost in staff time?', 'Hours every week across branches.', 14),
        ],
        pays: [
          Line('n3a', 'How helpful would shared records across branches be?', 'Huge. Continuity of care.'),
          Line('n3b', 'What would it mean for your patients?', 'Less hassle and better care.'),
        ],
        feature: 'It syncs records across branches in the cloud.',
        advantage: 'Cloud sync gives each branch the same up-to-date record.',
        benefit:
            'You want continuity across branches. Cloud sync gives every branch the same record.',
        benefitReply: 'That would be a big win.',
      ),
    ],
    decoys: [
      Decoy('Parking', Line('d1', 'Is parking a problem for your patients?', 'No, we have plenty.')),
      Decoy('Reception space', Line('d2', 'Is your reception area too small?', 'It is fine.')),
    ],
  ),

  // ───────────────────────── Level 4: major sale, indirect buyer ─────────────────────────
  const Scenario(
    id: 'fleet',
    title: 'Swift Logistics',
    customer: 'Mr. Anwar',
    role: 'Operations head',
    product: 'FleetTrack GPS platform',
    blurb:
        'The most expensive deal, and Mr. Anwar needs his CEO\'s approval. Get him to describe the benefits himself so he can sell it internally.',
    cost: 95,
    explicitAt: 55,
    turns: 26,
    target: 4,
    decisionMaker: false,
    concern: 'How long would installation keep my trucks off the road?',
    concernAnswer: 'About 40 minutes per truck, and we schedule it overnight.',
    dump:
        'FleetTrack offers live GPS, ETA updates, fuel and idling reports, geofences, driver scoring, maintenance alerts, and an open API.',
    situation: [
      Line('s1', 'How many trucks are in your fleet?', 'About 60 trucks.'),
      Line('s2', 'How do you track them today?', 'Drivers call in at checkpoints.'),
      Line('s3', 'How many dispatchers do you have?', 'Four, working in shifts.'),
      Line('s4', 'What contracts do you serve?', 'Mostly retail and food distribution.'),
    ],
    problems: [
      ProblemDef(
        id: 'late',
        name: 'Late deliveries',
        base: 12,
        q: Line('p1', 'How reliable are your delivery times right now?',
            'Not great. Maybe one in five is late.'),
        imps: [
          Line('i1a', 'What happens when a delivery is late for a retail client?',
              'They fine us or cut orders.', 18),
          Line('i1b', 'How much do penalties cost per month?', 'Around 8,000.', 20),
          Line('i1c', 'What does it do to your contract renewals?', 'Two clients have warned us.', 18),
        ],
        pays: [
          Line('n1a', 'How valuable would consistent on-time delivery be?', 'It would protect our biggest contracts.'),
          Line('n1b', 'How would that help at renewal time?', 'We could negotiate better rates.'),
        ],
        feature: 'It gives real-time GPS with ETA updates.',
        advantage: 'ETA updates let dispatchers re-route before a delay happens.',
        benefit:
            'You want to protect your contracts. Live ETAs let you fix delays before clients notice.',
        benefitReply: 'That is exactly what keeps me up at night.',
      ),
      ProblemDef(
        id: 'fuel',
        name: 'Fuel waste',
        base: 10,
        q: Line('p2', 'How closely do you monitor fuel use per truck?',
            'Barely. We only see monthly totals.'),
        imps: [
          Line('i2a', 'How much fuel do you think goes to detours and idling?', 'Maybe 10 to 15 percent.', 18),
          Line('i2b', 'What does that add up to over a year?', 'A six-figure sum.', 20),
          Line('i2c', 'How does it affect your margins?', 'They are thin. Every dollar matters.', 16),
        ],
        pays: [
          Line('n2a', 'How helpful would fuel visibility be?', 'I could cut idling quickly.'),
          Line('n2b', 'What would saving ten percent mean for your margins?', 'That alone would pay for a lot.'),
        ],
        feature: 'It produces fuel and idling reports per vehicle.',
        advantage: 'Per-truck reports show where fuel is being wasted.',
        benefit:
            'You want to protect thin margins. Per-truck fuel reports show exactly where the waste is.',
        benefitReply: 'Yes. That is real money.',
      ),
      ProblemDef(
        id: 'theft',
        name: 'Cargo loss and unauthorized trips',
        base: 12,
        q: Line('p3', 'Have you had any cargo loss or unauthorized trips?',
            'Yes. Two incidents this year.'),
        imps: [
          Line('i3a', 'What did those incidents cost you?', 'Cargo plus claims, about 30,000.', 22),
          Line('i3b', 'How did your insurer react?', 'Premiums went up.', 16),
          Line('i3c', 'How do you find out a truck left its route?', 'We usually do not, until later.', 16),
        ],
        pays: [
          Line('n3a', 'How important is it to know immediately when a truck leaves its route?', 'Very. That would deter theft.'),
          Line('n3b', 'How would that affect your insurance costs?', 'They would likely come down.'),
        ],
        feature: 'It has geofence alerts and route-deviation warnings.',
        advantage: 'Geofence alerts tell you instantly when a truck leaves its route.',
        benefit:
            'You want to stop losses. Route-deviation alerts let you act as it happens.',
        benefitReply: 'That would have saved us last quarter.',
      ),
    ],
    decoys: [
      Decoy('Driver uniforms', Line('d1', 'Are driver uniforms a concern?', 'Not at all.')),
      Decoy('Warehouse size', Line('d2', 'Is your warehouse too small?', 'No, we have room.')),
    ],
  ),
];
