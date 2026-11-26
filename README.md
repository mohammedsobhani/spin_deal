# SPIN Deal

SPIN Deal is a Flutter game about consultative selling. In each level, help a
customer's problems outweigh the cost of a product on an animated 2D balance.
The game uses SPIN-style questions to teach players to uncover problems, grow
their impact, and connect solutions to customer-stated needs.

## Features

- Four campaign scenarios, from a neighborhood café to a logistics company.
- A custom-painted, animated balance arena with draggable problem cards.
- Trust, patience, limited moves, and customer reactions that respond to play.
- Implication and Need-payoff questions, plus concern checks and deal proposals.
- Stars, level unlocks, and campaign progress saved locally.
- A guide to the sales concepts behind the game.

## Play

1. Select an unlocked scenario from the level screen.
2. Optionally choose likely customer problems during pre-call planning.
3. Start the game, then drag a problem card onto the left balance pan. You can
   also tap a card to add it.
4. Ask Implication questions to increase the problem's weight. Ask
   Need-payoff questions to uncover what the customer values.
5. Check concerns, summarize, and propose a realistic next step before moves
   or patience run out.

## Run locally

Requires the Flutter SDK. This repository currently includes web and Windows
platform targets.

```powershell
flutter pub get
flutter run -d chrome
```

To run the Windows desktop version instead:

```powershell
flutter run -d windows
```

## Verify

```powershell
flutter analyze
flutter test
```

## Project layout

| Path | Purpose |
|---|---|
| `lib/main.dart` | App entry point and theme setup |
| `lib/data.dart` | Four campaign scenarios and their question content |
| `lib/models.dart` | Scenario, problem, and question data models |
| `lib/engine.dart` | Conversation rules, scoring, and game state |
| `lib/progress.dart` | Local star and unlock persistence |
| `lib/screens/balance_game.dart` | Playable 2D balance arena |
| `lib/screens/` | Home, planning, game, results, and guide screens |
| `lib/widgets.dart` | Reusable balance, meter, and star widgets |
| `test/` | Engine and widget tests |

Add or edit campaign scenarios in `lib/data.dart`; the game rules are in
`lib/engine.dart`.
