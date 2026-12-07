import 'package:flutter/services.dart';

/// Platform bridge to iOS `ActivityKit` Dynamic Island (`ios/LiveActivity/`)
/// and Android Live Updates notification chips.
///
/// Fails gracefully on platforms where the native extension isn't attached
/// (such as widget tests or desktop/web previews) while keeping the exact
/// contract used by the SwiftUI `LegacyLiveActivityWidget`.
class LiveActivityChannel {
  static const MethodChannel _channel = MethodChannel(
    'com.legacysports.native/live_activity',
  );

  static Future<void> syncDraftActivity({
    required String leagueName,
    required int round,
    required int pick,
    required int secondsRemaining,
    required bool isOnTheClock,
  }) async {
    try {
      await _channel.invokeMethod<void>('updateDraftActivity', {
        'leagueName': leagueName,
        'round': round,
        'pick': pick,
        'secondsRemaining': secondsRemaining,
        'isOnTheClock': isOnTheClock,
      });
    } on MissingPluginException {
      // Expected in test/web environments without the native iOS extension.
    } on PlatformException {
      // Non-fatal: UI still renders the in-app Dynamic Live Island pill.
    }
  }

  static Future<void> syncMatchupActivity({
    required String leagueName,
    required String myTeam,
    required double myScore,
    required String oppTeam,
    required double oppScore,
    required int winProbability,
  }) async {
    try {
      await _channel.invokeMethod<void>('updateMatchupActivity', {
        'leagueName': leagueName,
        'myTeam': myTeam,
        'myScore': myScore,
        'oppTeam': oppTeam,
        'oppScore': oppScore,
        'winProbability': winProbability,
      });
    } on MissingPluginException {
      // Expected outside native iOS/Android runtime.
    } on PlatformException {
      // Non-fatal fallback.
    }
  }
}
