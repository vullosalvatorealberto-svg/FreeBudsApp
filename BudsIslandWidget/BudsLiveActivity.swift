import ActivityKit
import SwiftUI
import WidgetKit

struct BudsLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BudsAttributes.self) { context in
            // Lock Screen / Banner presentation
            LockScreenBudsBanner(context: context)
                .activityBackgroundTint(Color.black.opacity(0.78))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded Dynamic Island (long-press on iPhone 15)
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(accentColor(for: context.state).opacity(0.22))
                                .frame(width: 38, height: 38)
                            Image(systemName: "beats.earphones")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(accentColor(for: context.state))
                        }
                    }
                    .padding(.leading, 4)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    HStack(spacing: 5) {
                        Circle()
                            .fill(accentColor(for: context.state))
                            .frame(width: 7, height: 7)
                        Text(statusBadgeText(for: context.state))
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(accentColor(for: context.state))
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(accentColor(for: context.state).opacity(0.16), in: Capsule())
                    .padding(.trailing, 4)
                }

                DynamicIslandExpandedRegion(.center) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(context.attributes.deviceName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(context.state.connectionProfile)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.72))
                            .lineLimit(1)
                    }
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Label(context.state.audioModeLabel, systemImage: "waveform")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.white.opacity(0.86))

                        Spacer()

                        Label("\(context.state.outputVolumePercent)% Vol", systemImage: "speaker.wave.2.fill")
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.white.opacity(0.86))
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 7)
                    .background(Color.white.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            } compactLeading: {
                Image(systemName: "beats.earphones")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(accentColor(for: context.state))
                    .padding(.leading, 2)
            } compactTrailing: {
                HStack(spacing: 3) {
                    Circle()
                        .fill(accentColor(for: context.state))
                        .frame(width: 6, height: 6)
                    Text(context.attributes.modelBadge)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                }
                .padding(.trailing, 2)
            } minimal: {
                ZStack {
                    Image(systemName: "beats.earphones")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(accentColor(for: context.state))
                }
            }
            .keylineTint(accentColor(for: context.state))
        }
    }

    private func accentColor(for state: BudsAttributes.ContentState) -> Color {
        if state.isConnected {
            return .green
        }
        if state.isDemoMode {
            return .orange
        }
        return .cyan
    }

    private func statusBadgeText(for state: BudsAttributes.ContentState) -> String {
        if state.isConnected {
            return "Connected"
        }
        if state.isDemoMode {
            return "Demo"
        }
        return "Standby"
    }
}

private struct LockScreenBudsBanner: View {
    let context: ActivityViewContext<BudsAttributes>

    private var accentColor: Color {
        if context.state.isConnected {
            return .green
        }
        if context.state.isDemoMode {
            return .orange
        }
        return .cyan
    }

    private var statusText: String {
        if context.state.isConnected {
            return "Connected"
        }
        if context.state.isDemoMode {
            return "Demo Mode"
        }
        return "Listening"
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(accentColor.opacity(0.2))
                    .frame(width: 48, height: 48)
                Image(systemName: "beats.earphones")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(accentColor)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(context.attributes.deviceName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)

                Text("\(context.state.connectionProfile) • \(context.state.audioModeLabel)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 5) {
                    Circle()
                        .fill(accentColor)
                        .frame(width: 7, height: 7)
                    Text(statusText)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(accentColor)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(accentColor.opacity(0.16), in: Capsule())

                Text("Vol \(context.state.outputVolumePercent)%")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
