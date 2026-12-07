import ActivityKit
import SwiftUI
import WidgetKit

/// Native iOS SwiftUI Dynamic Island + Lock Screen Live Activity for Legacy Sports.
/// Add this target as a Widget Extension in Xcode and connect `LiveActivityChannel`
/// inside `AppDelegate.swift` to drive live draft clocks and matchup scores natively.
@available(iOS 16.2, *)
public struct LegacyLiveActivityWidget: Widget {
    public init() {}

    public var body: some WidgetConfiguration {
        ActivityConfiguration(for: LegacyDraftAttributes.self) { context in
            // Lock Screen / Notification Center Banner
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(context.attributes.leagueName.uppercased())
                        .font(.caption.weight(.heavy))
                        .foregroundStyle(Color(red: 0.83, green: 0.73, blue: 0.47))
                    Spacer()
                    Text(clockLabel(context.state.secondsRemaining))
                        .font(.subheadline.monospacedDigit().bold())
                        .foregroundStyle(
                            context.state.isOnTheClock
                                ? Color(red: 0.90, green: 0.22, blue: 0.31)
                                : .white
                        )
                }

                HStack(alignment: .firstTextBaseline) {
                    Text(
                        context.state.isOnTheClock
                            ? "ON THE CLOCK · RD \(context.state.round) PK \(context.state.pick)"
                            : "AI PICKING · RD \(context.state.round)"
                    )
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    Spacer()
                    Text("Queue: \(context.state.topQueuedPlayer)")
                        .font(.caption)
                        .foregroundStyle(Color(red: 0.61, green: 0.67, blue: 0.77))
                }
            }
            .padding(16)
            .activityBackgroundTint(Color(red: 0.04, green: 0.06, blue: 0.10))
            .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("LEGACY")
                            .font(.caption2.weight(.heavy))
                            .foregroundStyle(Color(red: 0.83, green: 0.73, blue: 0.47))
                        Text("RD \(context.state.round) · PK \(context.state.pick)")
                            .font(.subheadline.monospacedDigit().bold())
                            .foregroundStyle(.white)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(clockLabel(context.state.secondsRemaining))
                        .font(.title3.monospacedDigit().bold())
                        .foregroundStyle(
                            context.state.isOnTheClock
                                ? Color(red: 0.90, green: 0.22, blue: 0.31)
                                : Color(red: 0.83, green: 0.73, blue: 0.47)
                        )
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text(context.attributes.leagueName)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(
                            String(
                                format: "%.1f – %.1f",
                                context.state.myTeamScore,
                                context.state.opponentScore
                            )
                        )
                        .font(.caption.monospacedDigit().bold())
                        .foregroundStyle(Color(red: 0.83, green: 0.73, blue: 0.47))
                    }
                }
            } compactLeading: {
                Text("RD\(context.state.round)")
                    .font(.caption2.monospacedDigit().bold())
                    .foregroundStyle(Color(red: 0.83, green: 0.73, blue: 0.47))
            } compactTrailing: {
                Text(clockLabel(context.state.secondsRemaining))
                    .font(.caption2.monospacedDigit().bold())
                    .foregroundStyle(
                        context.state.isOnTheClock
                            ? Color(red: 0.90, green: 0.22, blue: 0.31)
                            : .white
                    )
            } minimal: {
                Circle()
                    .fill(
                        context.state.isOnTheClock
                            ? Color(red: 0.77, green: 0.12, blue: 0.23)
                            : Color(red: 0.77, green: 0.65, blue: 0.35)
                    )
                    .frame(width: 10, height: 10)
            }
        }
    }

    private func clockLabel(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}
