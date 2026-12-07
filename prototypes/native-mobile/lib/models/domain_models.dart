import 'package:flutter/foundation.dart';

enum SportKind { baseball, football }

enum LeaguePhase { liveDraft, active, preDraft }

enum TradeStatus { pending, accepted, declined }

@immutable
class CareerSeasonPoint {
  const CareerSeasonPoint({required this.year, required this.fantasyPoints});

  final String year;
  final double fantasyPoints;
}

@immutable
class HistoricGameLog {
  const HistoricGameLog({
    required this.date,
    required this.opponent,
    required this.statLine,
    required this.fantasyPoints,
  });

  final String date;
  final String opponent;
  final String statLine;
  final double fantasyPoints;
}

@immutable
class HistoricalPlayer {
  const HistoricalPlayer({
    required this.id,
    required this.sport,
    required this.name,
    required this.position,
    required this.era,
    required this.teams,
    required this.careerFpts,
    required this.headlineStats,
    required this.keyMetrics,
    required this.careerArc,
    required this.landmarkLogs,
    required this.scoutingNote,
  });

  final String id;
  final SportKind sport;
  final String name;
  final String position;
  final String era;
  final String teams;
  final int careerFpts;
  final String headlineStats;
  final Map<String, String> keyMetrics;
  final List<CareerSeasonPoint> careerArc;
  final List<HistoricGameLog> landmarkLogs;
  final String scoutingNote;
}

/// A starter or bench slot inside a league roster.
/// Starter slots carry normalized `(fieldX, fieldY)` coordinates (0..1)
/// so the interactive baseball diamond / football formation renders them natively.
class RosterSlot {
  RosterSlot({
    required this.slotLabel,
    required this.isStarter,
    required this.playerId,
    required this.playerName,
    required this.position,
    required this.projectedPts,
    required this.livePts,
    required this.liveNote,
    this.fieldX = 0.5,
    this.fieldY = 0.5,
  });

  String slotLabel;
  bool isStarter;
  String playerId;
  String playerName;
  String position;
  double projectedPts;
  double livePts;
  String liveNote;
  double fieldX;
  double fieldY;
}

@immutable
class StandingRow {
  const StandingRow({
    required this.rank,
    required this.teamName,
    required this.isMine,
    required this.wins,
    required this.losses,
    required this.pointsFor,
    required this.streak,
  });

  final int rank;
  final String teamName;
  final bool isMine;
  final int wins;
  final int losses;
  final double pointsFor;
  final String streak;
}

class TradeOffer {
  TradeOffer({
    required this.id,
    required this.fromTeam,
    required this.receivePlayers,
    required this.sendPlayers,
    required this.fairnessScore,
    required this.managerNote,
    this.status = TradeStatus.pending,
  });

  final int id;
  final String fromTeam;
  final List<String> receivePlayers;
  final List<String> sendPlayers;
  final int fairnessScore;
  final String managerNote;
  TradeStatus status;
}

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    required this.isMe,
  });

  final int id;
  final String sender;
  final String text;
  final String timestamp;
  final bool isMe;
}

class LeagueModel {
  LeagueModel({
    required this.id,
    required this.name,
    required this.monogram,
    required this.sport,
    required this.phase,
    required this.phaseBadge,
    required this.weekLabel,
    required this.myTeamName,
    required this.opponentTeamName,
    required this.record,
    required this.rank,
    required this.teamCount,
    required this.opponentScore,
    required this.winProbability,
    required this.commissionerNote,
    required this.roster,
    required this.freeAgentIds,
    required this.standings,
    required this.trades,
    required this.chat,
  });

  final int id;
  final String name;
  final String monogram;
  final SportKind sport;
  final LeaguePhase phase;
  final String phaseBadge;
  final String weekLabel;
  final String myTeamName;
  final String opponentTeamName;
  final String record;
  final int rank;
  final int teamCount;
  final double opponentScore;
  final int winProbability;
  final String commissionerNote;
  final List<RosterSlot> roster;
  final List<String> freeAgentIds;
  final List<StandingRow> standings;
  final List<TradeOffer> trades;
  final List<ChatMessage> chat;

  double get myLiveScore => roster
      .where((slot) => slot.isStarter)
      .fold(0.0, (sum, slot) => sum + slot.livePts);

  double get myProjectedScore => roster
      .where((slot) => slot.isStarter)
      .fold(0.0, (sum, slot) => sum + slot.projectedPts);
}

@immutable
class DraftPickRecord {
  const DraftPickRecord({
    required this.round,
    required this.overallPick,
    required this.teamName,
    required this.isMine,
    required this.playerId,
    required this.playerName,
    required this.position,
  });

  final int round;
  final int overallPick;
  final String teamName;
  final bool isMine;
  final String playerId;
  final String playerName;
  final String position;
}

@immutable
class LiveScoreGame {
  const LiveScoreGame({
    required this.id,
    required this.sport,
    required this.awayCode,
    required this.awayScore,
    required this.homeCode,
    required this.homeScore,
    required this.isLive,
    required this.isFinal,
    required this.statusLabel,
  });

  final int id;
  final SportKind sport;
  final String awayCode;
  final int awayScore;
  final String homeCode;
  final int homeScore;
  final bool isLive;
  final bool isFinal;
  final String statusLabel;
}

@immutable
class WhoAmIPuzzle {
  const WhoAmIPuzzle({
    required this.answerPlayerId,
    required this.answerName,
    required this.clues,
    required this.choices,
  });

  final String answerPlayerId;
  final String answerName;
  final List<String> clues;
  final List<String> choices;
}

class LiveAlertItem {
  LiveAlertItem({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.unread = true,
  });

  final int id;
  final String category;
  final String title;
  final String body;
  final String timeAgo;
  bool unread;
}
