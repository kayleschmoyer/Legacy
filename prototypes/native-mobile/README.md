# Legacy Sports — Native Mobile Prototype (Flutter + Swift ActivityKit)

A ground-up, native-first mobile app prototype built with **Flutter 3.50 (Dart 3.14 / Impeller)** and a **SwiftUI ActivityKit Dynamic Island extension**, modeled strictly on the website's domain capabilities (`apps/web/src/`) and brand tokens (`lib/design-tokens/src/lib/colors.ts`, `docs/design/brand.md`) — without referencing or reusing `apps/app/`.

## How This Breaks Away from the Web Layout

Instead of shrinking `apps/web`'s card grids and 7-tab league chrome onto a phone, every core workflow is reimagined around native device primitives:

1. **Interactive Visual Diamond & Formation Field (`lib/widgets/field_canvas.dart`, `lib/screens/field_screen.dart`)**
   - Impeller `CustomPainter` renders a manicured baseball diamond (`LF`, `CF`, `RF`, `3B`, `SS`, `2B`, `1B`, `SP`, `C`) for MLB leagues and a yard-lined football formation (`WR`, `TE`, `QB`, `RB`, `LB`) for NFL leagues.
   - **Tap** any player medallion on the field to open the native Dugout Swap & Instant Waiver Claim sheet.
   - **Long-press** any player medallion for haptic **Peek & Pop** scouting.
2. **Dynamic Live Island + Real iOS `ActivityKit` Extension (`lib/widgets/dynamic_live_island.dart`, `ios/LiveActivity/`)**
   - Always-accessible expandable Live Activity pill showing your live draft clock and matchup margin, with one-tap **Quick Pick** straight from the island.
   - Wired via `MethodChannel` (`lib/platform/live_activity_channel.dart`) to real SwiftUI `ActivityKit` + `WidgetKit` views in `ios/LiveActivity/`.
3. **Swipeable Game Day Matchup Deck & Draft War Room (`lib/screens/game_day_screen.dart`, `lib/screens/war_room_screen.dart`)**
   - Full-bleed horizontal `PageView` matchup cards with broadcast tabular-nums scoreboards.
   - Gesture-driven Draft Big-Board deck: **swipe right to draft**, **swipe left to pass**, with haptic feedback and simulated AI turns.
   - Playable **Who Am I?** progressive clue stack built right into the War Room.
4. **Touch-Scrubbable Career Arc Chart & Long-Press Peek (`lib/widgets/career_arc_chart.dart`, `lib/widgets/player_peek_overlay.dart`, `lib/screens/vault_screen.dart`)**
   - Drag horizontally across any legend's Career Arc chart to scrub seasons with haptic ticks.
   - Long-press any player row in the Vault to open a frosted-glass Peek & Pop scouting card.
5. **Floating Frosted-Glass Pill Navigation (`lib/screens/app_shell.dart`)**
   - Four focused native destinations (**Game Day**, **Field**, **War Room**, **Vault**) + native bottom sheet for **Alerts** and **Profile / Dark & Light Theme**.

## Running & Verifying Locally

```bash
cd prototypes/native-mobile
flutter pub get
flutter analyze
flutter test
flutter run          # iOS Simulator, Android Emulator, or Chrome
```

## Wiring the iOS Dynamic Island in Xcode

1. Open `prototypes/native-mobile/ios/Runner.xcworkspace` in Xcode.
2. Add a **Widget Extension** target (`Include Live Activity` checked) and add `ios/LiveActivity/LegacyLiveActivityAttributes.swift` and `ios/LiveActivity/LegacyLiveActivityWidget.swift` to the extension target.
3. Add `NSSupportsLiveActivities = YES` to `ios/Runner/Info.plist`.
4. Handle `com.legacysports.native/live_activity` in `AppDelegate.swift` to start/update `Activity<LegacyDraftAttributes>`.
