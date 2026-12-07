import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:legacy_native_prototype/models/domain_models.dart';
import 'package:legacy_native_prototype/models/seed_data.dart';
import 'package:legacy_native_prototype/platform/live_activity_channel.dart';

class AppController extends ChangeNotifier {
  AppController({bool enableTimers = true}) {
    _leagues = SeedData.buildInitialLeagues();
    _draftPicks = List<DraftPickRecord>.from(SeedData.buildInitialDraftPicks());
    _alerts = SeedData.buildInitialAlerts();
    if (enableTimers) {
      _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_isOnTheClock) {
          _draftSecondsRemaining =
              _draftSecondsRemaining > 1 ? _draftSecondsRemaining - 1 : 90;
          notifyListeners();
        }
      });
    }
  }

  Timer? _clockTimer;
  Timer? _aiPickTimer;

  // Navigation & Theme
  int _selectedNavIndex = 0; // 0: Game Day, 1: Field, 2: War Room, 3: Vault
  ThemeMode _themeMode = ThemeMode.dark;
  bool _reduceMotion = false;
  bool _islandExpanded = false;

  // Leagues & Roster
  late List<LeagueModel> _leagues;
  int _activeLeagueIndex = 0;

  // Draft War Room
  late List<DraftPickRecord> _draftPicks;
  final List<String> _draftQueue = ['griffke02', 'johnsra05', 'maddugr01'];
  final Set<String> _passedDraftIds = {};
  int _draftRound = 3;
  int _draftPick = 7;
  int _draftSecondsRemaining = 78;
  bool _isOnTheClock = true;
  bool _autoPick = false;

  // Vault Compare
  final List<String> _compareIds = ['ruthba01', 'mayswi01'];

  // Playable Minigame: Who Am I?
  int _whoAmIIndex = 0;
  int _whoAmICluesRevealed = 1;
  bool _whoAmISolved = false;
  int _whoAmIBestScore = 480;
  int? _whoAmILastScore;
  final Set<String> _whoAmIWrongGuesses = {};

  // Alerts & Preferences
  late List<LiveAlertItem> _alerts;
  bool _pushDraftAlerts = true;
  bool _pushCloseMatchups = true;
  bool _pushTradeOffers = true;

  // Getters
  int get selectedNavIndex => _selectedNavIndex;
  ThemeMode get themeMode => _themeMode;
  bool get reduceMotion => _reduceMotion;
  bool get islandExpanded => _islandExpanded;

  List<LeagueModel> get leagues => List.unmodifiable(_leagues);
  int get activeLeagueIndex => _activeLeagueIndex;
  LeagueModel get activeLeague => _leagues[_activeLeagueIndex];

  List<DraftPickRecord> get draftPicks => List.unmodifiable(_draftPicks);
  List<String> get draftQueue => List.unmodifiable(_draftQueue);
  int get draftRound => _draftRound;
  int get draftPick => _draftPick;
  int get draftSecondsRemaining => _draftSecondsRemaining;
  bool get isOnTheClock => _isOnTheClock;
  bool get autoPick => _autoPick;

  List<String> get compareIds => List.unmodifiable(_compareIds);

  WhoAmIPuzzle get currentPuzzle => SeedData.whoAmIPuzzles[_whoAmIIndex];
  int get whoAmIIndex => _whoAmIIndex;
  int get whoAmICluesRevealed => _whoAmICluesRevealed;
  bool get whoAmISolved => _whoAmISolved;
  int get whoAmIBestScore => _whoAmIBestScore;
  int? get whoAmILastScore => _whoAmILastScore;
  Set<String> get whoAmIWrongGuesses => Set.unmodifiable(_whoAmIWrongGuesses);

  List<LiveAlertItem> get alerts => List.unmodifiable(_alerts);
  int get unreadAlertCount => _alerts.where((a) => a.unread).length;
  bool get pushDraftAlerts => _pushDraftAlerts;
  bool get pushCloseMatchups => _pushCloseMatchups;
  bool get pushTradeOffers => _pushTradeOffers;

  HistoricalPlayer? playerById(String id) {
    for (final p in SeedData.players) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<HistoricalPlayer> get availableDraftPlayers {
    final draftedIds = _draftPicks.map((p) => p.playerId).toSet();
    final remaining = SeedData.players
        .where(
          (p) =>
              p.sport == SportKind.baseball &&
              !draftedIds.contains(p.id) &&
              !_passedDraftIds.contains(p.id),
        )
        .toList();
    if (remaining.isEmpty && _passedDraftIds.isNotEmpty) {
      return SeedData.players
          .where(
            (p) => p.sport == SportKind.baseball && !draftedIds.contains(p.id),
          )
          .toList();
    }
    return remaining;
  }

  // Navigation Actions
  void setNavIndex(int index) {
    if (_selectedNavIndex == index) return;
    _selectedNavIndex = index;
    _islandExpanded = false;
    unawaited(HapticFeedback.selectionClick());
    notifyListeners();
  }

  void toggleIsland() {
    _islandExpanded = !_islandExpanded;
    unawaited(HapticFeedback.lightImpact());
    notifyListeners();
  }

  void collapseIsland() {
    if (!_islandExpanded) return;
    _islandExpanded = false;
    notifyListeners();
  }

  void setActiveLeague(int index) {
    if (index < 0 || index >= _leagues.length) return;
    _activeLeagueIndex = index;
    final lg = activeLeague;
    unawaited(
      LiveActivityChannel.syncMatchupActivity(
        leagueName: lg.name,
        myTeam: lg.myTeamName,
        myScore: lg.myLiveScore,
        oppTeam: lg.opponentTeamName,
        oppScore: lg.opponentScore,
        winProbability: lg.winProbability,
      ),
    );
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void toggleReduceMotion() {
    _reduceMotion = !_reduceMotion;
    notifyListeners();
  }

  void togglePushPref(String key) {
    if (key == 'draft') _pushDraftAlerts = !_pushDraftAlerts;
    if (key == 'matchup') _pushCloseMatchups = !_pushCloseMatchups;
    if (key == 'trade') _pushTradeOffers = !_pushTradeOffers;
    notifyListeners();
  }

  // Field / Roster Actions
  String swapStarterWithBench(RosterSlot starter, RosterSlot bench) {
    final prevStarterName = starter.playerName;
    final prevStarterId = starter.playerId;
    final prevStarterPos = starter.position;
    final prevStarterProj = starter.projectedPts;
    final prevStarterLive = starter.livePts;
    final prevStarterNote = starter.liveNote;

    starter
      ..playerId = bench.playerId
      ..playerName = bench.playerName
      ..position = bench.position
      ..projectedPts = bench.projectedPts
      ..livePts = bench.livePts
      ..liveNote = bench.liveNote;

    bench
      ..playerId = prevStarterId
      ..playerName = prevStarterName
      ..position = prevStarterPos
      ..projectedPts = prevStarterProj
      ..livePts = prevStarterLive
      ..liveNote = prevStarterNote;

    unawaited(HapticFeedback.mediumImpact());
    notifyListeners();
    return '${starter.playerName} subbed in at ${starter.slotLabel}';
  }

  String? claimFreeAgentIntoStarter(RosterSlot starter, String freeAgentId) {
    final lg = activeLeague;
    final player = playerById(freeAgentId);
    if (player == null) return null;
    lg.freeAgentIds.remove(freeAgentId);
    // Move displaced starter to bench
    lg.roster.add(
      RosterSlot(
        slotLabel: 'BN',
        isStarter: false,
        playerId: starter.playerId,
        playerName: starter.playerName,
        position: starter.position,
        projectedPts: starter.projectedPts,
        livePts: starter.livePts,
        liveNote: starter.liveNote,
      ),
    );
    starter
      ..playerId = player.id
      ..playerName = player.name
      ..position = player.position
      ..projectedPts = 24.4
      ..livePts = 26.0
      ..liveNote = 'Waiver Claim · Active';
    unawaited(HapticFeedback.mediumImpact());
    notifyListeners();
    return 'Claimed ${player.name} directly to ${starter.slotLabel}';
  }

  void respondToTrade(int tradeId, TradeStatus status) {
    for (final tr in activeLeague.trades) {
      if (tr.id == tradeId) {
        tr.status = status;
        unawaited(HapticFeedback.mediumImpact());
        notifyListeners();
        break;
      }
    }
  }

  void sendLeagueMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    activeLeague.chat.add(
      ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch,
        sender: 'KayleM',
        text: trimmed,
        timestamp: 'Just now',
        isMe: true,
      ),
    );
    notifyListeners();
  }

  void createLeague({
    required String name,
    required SportKind sport,
    required int teamCount,
  }) {
    final cleanName = name.trim().isEmpty ? 'Ebbets Field Legends' : name.trim();
    final parts = cleanName.split(RegExp(r'\s+'));
    final monogram = parts.length > 1
        ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
        : cleanName.substring(0, cleanName.length >= 2 ? 2 : 1).toUpperCase();
    final template = SeedData.buildInitialLeagues()
        .firstWhere((l) => l.sport == sport);
    final newLeague = LeagueModel(
      id: DateTime.now().millisecondsSinceEpoch,
      name: cleanName,
      monogram: monogram,
      sport: sport,
      phase: LeaguePhase.preDraft,
      phaseBadge: 'PRE-DRAFT',
      weekLabel: 'Season 1',
      myTeamName: 'My Legacy Club',
      opponentTeamName: 'TBD',
      record: '0-0',
      rank: 1,
      teamCount: teamCount,
      opponentScore: 0,
      winProbability: 50,
      commissionerNote: 'Share invite code LEGACY-26 with your league mates.',
      roster: template.roster,
      freeAgentIds: template.freeAgentIds,
      standings: template.standings,
      trades: [],
      chat: [
        ChatMessage(
          id: 1,
          sender: 'Legacy Bot',
          text: '$cleanName created! Invite code: LEGACY-26.',
          timestamp: 'Just now',
          isMe: false,
        ),
      ],
    );
    _leagues.insert(0, newLeague);
    _activeLeagueIndex = 0;
    notifyListeners();
  }

  // Draft War Room Actions
  void toggleAutoPick() {
    _autoPick = !_autoPick;
    notifyListeners();
  }

  void passOnDraftPlayer(String playerId) {
    _passedDraftIds.add(playerId);
    unawaited(HapticFeedback.lightImpact());
    notifyListeners();
  }

  void resetPassedDraftDeck() {
    _passedDraftIds.clear();
    notifyListeners();
  }

  void toggleDraftQueue(String playerId) {
    if (_draftQueue.contains(playerId)) {
      _draftQueue.remove(playerId);
    } else {
      _draftQueue.add(playerId);
    }
    unawaited(HapticFeedback.selectionClick());
    notifyListeners();
  }

  String? draftPlayer(String playerId) {
    if (!_isOnTheClock) return null;
    final player = playerById(playerId);
    if (player == null) return null;

    _draftPicks.add(
      DraftPickRecord(
        round: _draftRound,
        overallPick: _draftPicks.length + 1,
        teamName: 'Bronx Bombers Club',
        isMine: true,
        playerId: player.id,
        playerName: player.name,
        position: player.position,
      ),
    );
    _draftQueue.remove(player.id);
    _passedDraftIds.remove(player.id);
    _isOnTheClock = false;
    _draftPick += 1;
    unawaited(HapticFeedback.heavyImpact());
    unawaited(
      LiveActivityChannel.syncDraftActivity(
        leagueName: 'Founders Park Classic',
        round: _draftRound,
        pick: _draftPick,
        secondsRemaining: _draftSecondsRemaining,
        isOnTheClock: false,
      ),
    );
    notifyListeners();

    _aiPickTimer?.cancel();
    _aiPickTimer = Timer(const Duration(milliseconds: 1100), _runAiTurn);
    return 'Drafted ${player.name} (${player.position})';
  }

  void _runAiTurn() {
    final pool = availableDraftPlayers;
    if (pool.isNotEmpty) {
      final pick = pool.first;
      _draftPicks.add(
        DraftPickRecord(
          round: _draftRound,
          overallPick: _draftPicks.length + 1,
          teamName: 'Bayview Pelicans',
          isMine: false,
          playerId: pick.id,
          playerName: pick.name,
          position: pick.position,
        ),
      );
      _draftQueue.remove(pick.id);
    }
    _draftRound += 1;
    _draftPick = 1;
    _draftSecondsRemaining = 90;
    _isOnTheClock = true;
    unawaited(
      LiveActivityChannel.syncDraftActivity(
        leagueName: 'Founders Park Classic',
        round: _draftRound,
        pick: _draftPick,
        secondsRemaining: _draftSecondsRemaining,
        isOnTheClock: true,
      ),
    );
    notifyListeners();
  }

  // Vault Compare
  void toggleComparePlayer(String playerId) {
    if (_compareIds.contains(playerId)) {
      if (_compareIds.length > 1) _compareIds.remove(playerId);
    } else {
      if (_compareIds.length >= 2) _compareIds.removeAt(0);
      _compareIds.add(playerId);
    }
    notifyListeners();
  }

  // Playable Who Am I? Minigame
  void revealNextClue() {
    if (_whoAmICluesRevealed < currentPuzzle.clues.length) {
      _whoAmICluesRevealed += 1;
      unawaited(HapticFeedback.selectionClick());
      notifyListeners();
    }
  }

  bool submitWhoAmIGuess(String name) {
    if (name == currentPuzzle.answerName) {
      final score = (600 - _whoAmICluesRevealed * 100).clamp(100, 500);
      _whoAmISolved = true;
      _whoAmILastScore = score;
      if (score > _whoAmIBestScore) _whoAmIBestScore = score;
      unawaited(HapticFeedback.heavyImpact());
      notifyListeners();
      return true;
    } else {
      _whoAmIWrongGuesses.add(name);
      if (_whoAmICluesRevealed < currentPuzzle.clues.length) {
        _whoAmICluesRevealed += 1;
      }
      unawaited(HapticFeedback.mediumImpact());
      notifyListeners();
      return false;
    }
  }

  void nextWhoAmIPuzzle() {
    _whoAmIIndex = (_whoAmIIndex + 1) % SeedData.whoAmIPuzzles.length;
    _whoAmICluesRevealed = 1;
    _whoAmISolved = false;
    _whoAmIWrongGuesses.clear();
    notifyListeners();
  }

  // Alerts
  void markAllAlertsRead() {
    for (final a in _alerts) {
      a.unread = false;
    }
    notifyListeners();
  }

  void markAlertRead(int id) {
    for (final a in _alerts) {
      if (a.id == id) {
        a.unread = false;
        notifyListeners();
        break;
      }
    }
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _aiPickTimer?.cancel();
    super.dispose();
  }
}
