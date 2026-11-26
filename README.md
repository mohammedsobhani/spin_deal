# SPIN Deal

**SPIN Deal** is an interactive Flutter simulation game centered on consultative selling. In each level, players guide a customer through a discovery conversation—building the perceived value of their problems on an animated 2D balance scale until the cost of inaction outweighs the price of the solution. Powered by the **SPIN Selling** methodology, the game trains players to uncover latent pain points, amplify their business impact, and align solutions with explicit customer needs.

---

## Key Features

* **Progressive Campaign Scenarios:** Navigate four distinct business environments, scaling from a neighborhood café to an enterprise logistics firm.
* **Interactive 2D Balance Arena:** Experience a custom-painted, physics-inspired balance scale featuring responsive, draggable problem cards.
* **Dynamic Conversation Mechanics:** Manage customer trust, patience, and limited move counts with real-time behavioral reactions to your dialogue choices.
* **SPIN Questioning Framework:** Deploy **Implication** questions to compound problem weight and **Need-Payoff** questions to establish explicit value, alongside concern checks and deal closing proposals.
* **Local Progression Tracking:** Automatically persist star ratings, unlocked levels, and overall campaign progress locally.
* **Built-In Sales Playbook:** Reference an in-app guide covering the core consultative selling principles behind the gameplay.

---

## Gameplay Loop

1. **Select a Scenario:** Choose an unlocked business case from the campaign level screen.
2. **Pre-Call Planning (Optional):** Hypothesize and select likely customer pain points before entering the conversation.
3. **Identify & Weigh Problems:** Drag problem cards onto the left pan of the balance scale (or tap to place them) to establish initial pain points.
4. **Develop Value:** Ask **Implication** questions to increase the weight of identified problems, followed by **Need-Payoff** questions to uncover what the customer values most.
5. **Address Concerns & Close:** Resolve lingering objections, summarize key takeaways, and propose a realistic next step before running out of moves or customer patience.

---

## Getting Started

### Prerequisites

* [Flutter SDK](https://docs.flutter.dev/get-started/install) installed and configured on your machine.
* Currently supported target platforms: **Web** and **Windows Desktop**.

### Running Locally

1. **Install dependencies:**
   ```powershell
   flutter pub get
   ```

2. **Launch the application:**
   * **Web (Chrome):**
     ```powershell
     flutter run -d chrome
     ```
   * **Windows Desktop:**
     ```powershell
     flutter run -d windows
     ```

### Verification & Testing

Run static analysis and execute the test suite to verify your local environment:

```powershell
flutter analyze
flutter test
```

---

## Project Architecture

| Path | Description |
| :--- | :--- |
| `lib/main.dart` | Application entry point and global theme configuration. |
| `lib/data.dart` | Campaign scenario definitions and SPIN question banks. |
| `lib/models.dart` | Core data models for scenarios, problems, and dialogue options. |
| `lib/engine.dart` | State management, scoring logic, and conversation rules engine. |
| `lib/progress.dart` | Local storage persistence for star ratings and level unlocks. |
| `lib/screens/balance_game.dart` | Interactive 2D balance scale arena implementation. |
| `lib/screens/` | UI views for Home, Pre-Call Planning, Gameplay, Results, and Sales Guide. |
| `lib/widgets.dart` | Reusable UI components (balance scale, meters, star indicators). |
| `test/` | Unit and widget test suites covering game logic and UI rendering. |

### Customization

* **Scenarios & Content:** Add or modify campaign levels and dialogue trees in `lib/data.dart`.
* **Game Mechanics:** Adjust scoring weights, patience thresholds, and progression rules in `lib/engine.dart`.
