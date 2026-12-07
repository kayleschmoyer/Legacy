import ActivityKit
import Foundation

/// Shared ActivityAttributes for the native iOS Dynamic Island & Lock Screen
/// Live Activity driven by `LiveActivityChannel` (`com.legacysports.native/live_activity`).
@available(iOS 16.2, *)
public struct LegacyDraftAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var round: Int
        public var pick: Int
        public var secondsRemaining: Int
        public var isOnTheClock: Bool
        public var topQueuedPlayer: String
        public var myTeamScore: Double
        public var opponentScore: Double

        public init(
            round: Int,
            pick: Int,
            secondsRemaining: Int,
            isOnTheClock: Bool,
            topQueuedPlayer: String,
            myTeamScore: Double,
            opponentScore: Double
        ) {
            self.round = round
            self.pick = pick
            self.secondsRemaining = secondsRemaining
            self.isOnTheClock = isOnTheClock
            self.topQueuedPlayer = topQueuedPlayer
            self.myTeamScore = myTeamScore
            self.opponentScore = opponentScore
        }
    }

    public var leagueName: String
    public var teamName: String

    public init(leagueName: String, teamName: String) {
        self.leagueName = leagueName
        self.teamName = teamName
    }
}
