import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legacy_native_prototype/main.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';

void main() {
  testWidgets('navigates across Game Day, Field, War Room, and Vault', (
    tester,
  ) async {
    final controller = AppController(enableTimers: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(LegacyNativePrototypeApp(controller: controller));

    // Boots on Game Day with swipeable Matchup Deck
    expect(find.text('TONIGHT ON LEGACY'), findsOneWidget);
    expect(find.text('ON THIS DAY IN THE ARCHIVE'), findsOneWidget);

    // Switch to Field (Interactive Baseball Diamond)
    await tester.tap(find.byIcon(Icons.sports_baseball_rounded));
    await tester.pumpAndSettle();
    expect(find.text('BRONX BOMBERS CLUB'), findsOneWidget);
    expect(find.text('Ruth'), findsOneWidget);

    // Switch to War Room (Swipeable Live Draft Deck)
    await tester.tap(find.byIcon(Icons.bolt_rounded));
    await tester.pumpAndSettle();
    expect(find.text('LIVE DRAFT DECK'), findsOneWidget);
    expect(find.text('WHO AM I? TRIVIA'), findsOneWidget);

    // Switch to Vault (Historical Players)
    await tester.tap(find.byIcon(Icons.auto_graph_rounded));
    await tester.pumpAndSettle();
    expect(find.text('PLAYER VAULT'), findsOneWidget);
    expect(find.text('Babe Ruth'), findsOneWidget);
  });

  testWidgets('tapping a diamond starter swaps with a bench legend', (
    tester,
  ) async {
    final controller = AppController(enableTimers: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(LegacyNativePrototypeApp(controller: controller));

    // Open Field screen
    await tester.tap(find.byIcon(Icons.sports_baseball_rounded));
    await tester.pumpAndSettle();

    // Tap Babe Ruth on the baseball diamond -> opens Dugout Swap sheet
    await tester.tap(find.text('Ruth'));
    await tester.pumpAndSettle();
    expect(find.text('SUB FOR BABE RUTH'), findsOneWidget);

    // Swap with Ken Griffey Jr. from the dugout bench
    await tester.tap(find.text('Ken Griffey Jr.').last);
    await tester.pumpAndSettle();

    // Griffey Jr. is now positioned on the field diamond
    expect(find.text('Griffey Jr.'), findsOneWidget);
  });

  testWidgets('Dynamic Live Island expands and executes Quick Pick', (
    tester,
  ) async {
    final controller = AppController(enableTimers: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(LegacyNativePrototypeApp(controller: controller));
    final beforePicks = controller.draftPicks.length;

    // Expand Dynamic Live Island
    await tester.tap(find.textContaining('YOUR PICK'));
    await tester.pumpAndSettle();
    expect(find.text('Quick Pick'), findsOneWidget);

    // Trigger Quick Pick right from the island
    await tester.tap(find.text('Quick Pick'));
    await tester.pump();
    expect(controller.draftPicks.length, beforePicks + 1);

    // Let simulated AI pick settle cleanly so no pending timer remains
    await tester.pump(const Duration(milliseconds: 1200));
  });

  testWidgets('Who Am I trivia reveals clue and solves puzzle', (tester) async {
    final controller = AppController(enableTimers: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(LegacyNativePrototypeApp(controller: controller));

    // Open War Room -> Who Am I?
    await tester.tap(find.byIcon(Icons.bolt_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WHO AM I? TRIVIA'));
    await tester.pumpAndSettle();

    expect(find.text('CLUE 1 OF 4'), findsOneWidget);
    await tester.tap(find.text('Reveal Next Clue (-100 pts)'));
    await tester.pumpAndSettle();
    expect(find.text('CLUE 2 OF 4'), findsOneWidget);

    // Scroll to the 2x2 guess grid and submit winning guess (Pedro Martinez)
    final guessBtn = find.text('Pedro Martinez');
    await tester.ensureVisible(guessBtn);
    await tester.pumpAndSettle();
    await tester.tap(guessBtn);
    await tester.pumpAndSettle();
    expect(find.text('SOLVED — PEDRO MARTINEZ!'), findsOneWidget);
  });

  testWidgets('Profile sheet switches Dark and Light themes live', (
    tester,
  ) async {
    final controller = AppController(enableTimers: false);
    addTearDown(controller.dispose);

    await tester.pumpWidget(LegacyNativePrototypeApp(controller: controller));
    expect(controller.themeMode, ThemeMode.dark);

    await tester.tap(find.text('KM'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Light Mode'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.light);
  });
}
