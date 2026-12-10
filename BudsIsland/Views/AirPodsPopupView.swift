import SwiftUI

/// AirPods-style frosted bottom-sheet card presented with smooth spring physics.
struct AirPodsPopupView: View {
    @EnvironmentObject private var audioRouteManager: AudioRouteManager
    @GestureState private var dragOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 14) {
            // Top grabber + header
            Capsule()
                .fill(Color.black.opacity(0.16))
                .frame(width: 38, height: 4.5)
                .padding(.top, 10)

            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 3) {
                    if audioRouteManager.isDemoMode {
                        Text("DEMO MODE")
                            .font(.caption2.weight(.bold))
                            .tracking(0.8)
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.orange.opacity(0.14), in: Capsule())
                    }

                    Text(audioRouteManager.activeDisplayName)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.primary)
                }

                Spacer()

                Button {
                    audioRouteManager.dismissPopup()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Close popup")
            }
            .padding(.horizontal, 22)

            // Stylized FreeBuds 5i graphic
            BudsGraphicView(
                isActive: audioRouteManager.isConnected,
                isDemo: audioRouteManager.isDemoMode,
                size: 94
            )

            // Connection & Audio Status Pill + Info Chips
            VStack(spacing: 9) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(statusDotColor)
                        .frame(width: 8, height: 8)

                    Text(statusHeadline)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.primary)
                }
                .padding(.horizontal, 13)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.05), in: Capsule())

                HStack(spacing: 10) {
                    infoChip(
                        icon: "waveform",
                        title: "Route",
                        value: audioRouteManager.connectionProfile
                    )

                    infoChip(
                        icon: "speaker.wave.2.fill",
                        title: "Volume",
                        value: "\(audioRouteManager.systemVolumePercent)%"
                    )

                    if let battery = audioRouteManager.iPhoneBatteryPercent {
                        infoChip(
                            icon: "iphone",
                            title: "iPhone",
                            value: "\(battery)%"
                        )
                    }
                }
                .padding(.horizontal, 18)
            }

            // Playback Controls + Native Audio Output Picker
            VStack(spacing: 10) {
                HStack(spacing: 12) {
                    HStack(spacing: 18) {
                        Button {
                            audioRouteManager.skipToPreviousTrack()
                        } label: {
                            Image(systemName: "backward.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .frame(width: 34, height: 34)
                        }
                        .accessibilityLabel("Previous track")

                        Button {
                            audioRouteManager.togglePlayPause()
                        } label: {
                            Image(systemName: audioRouteManager.isPlaying ? "pause.fill" : "play.fill")
                                .font(.system(size: 19, weight: .bold))
                                .frame(width: 40, height: 40)
                                .background(Color.black.opacity(0.08), in: Circle())
                        }
                        .accessibilityLabel(audioRouteManager.isPlaying ? "Pause" : "Play")

                        Button {
                            audioRouteManager.skipToNextTrack()
                        } label: {
                            Image(systemName: "forward.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .frame(width: 34, height: 34)
                        }
                        .accessibilityLabel("Next track")
                    }
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(Color.black.opacity(0.045), in: RoundedRectangle(cornerRadius: 16, style: .continuous))

                    // Native iOS AVRoutePickerView
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.black.opacity(0.045))
                        AudioRoutePickerView(tintColor: .label, activeTintColor: .systemBlue)
                            .frame(width: 36, height: 36)
                    }
                    .frame(width: 54, height: 52)
                    .accessibilityLabel("Switch audio output")
                }

                // Real iOS System Volume Slider (MPVolumeView)
                HStack(spacing: 10) {
                    Image(systemName: "speaker.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    SystemVolumeSlider(tintColor: .systemBlue)
                        .frame(height: 28)

                    Image(systemName: "speaker.wave.3.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.black.opacity(0.045), in: RoundedRectangle(cornerRadius: 14, style: .continuous))

                // HUAWEI Audio Connect Quick Shortcut
                Button {
                    audioRouteManager.openHuaweiAudioConnect()
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color.blue.opacity(0.14))
                                .frame(width: 36, height: 36)
                            Image(systemName: "waveform.circle.fill")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(.blue)
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text("ANC ed Effetti Sonori")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.primary)
                            Text("Apri HUAWEI Audio Connect")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        Image(systemName: "arrow.up.forward.app.fill")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.05), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)

            // Dynamic Island & Done Actions
            HStack(spacing: 10) {
                Button {
                    audioRouteManager.toggleLiveActivity()
                } label: {
                    Label(
                        audioRouteManager.isLiveActivityActive
                            ? "Stop Island"
                            : "Dynamic Island",
                        systemImage: audioRouteManager.isLiveActivityActive
                            ? "stop.circle.fill"
                            : "platter.filled.top.iphone"
                    )
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(
                        audioRouteManager.isLiveActivityActive
                            ? Color.red.opacity(0.14)
                            : Color.accentColor,
                        in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                    )
                    .foregroundStyle(audioRouteManager.isLiveActivityActive ? Color.red : Color.white)
                }

                Button {
                    audioRouteManager.dismissPopup()
                } label: {
                    Text("Done")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 22)
                        .padding(.vertical, 13)
                        .background(Color.black.opacity(0.06), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                        .foregroundStyle(.primary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
        }
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(.regularMaterial)
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .fill(Color.white.opacity(0.78))
            }
        )
        .overlay(
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .stroke(Color.white.opacity(0.88), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.18), radius: 28, y: 10)
        .padding(.horizontal, 12)
        .padding(.bottom, 10)
        .offset(y: max(0, dragOffset))
        .gesture(
            DragGesture()
                .updating($dragOffset) { value, state, _ in
                    if value.translation.height > 0 {
                        state = value.translation.height
                    }
                }
                .onEnded { value in
                    if value.translation.height > 90 {
                        audioRouteManager.dismissPopup()
                    }
                }
        )
    }

    private var statusDotColor: Color {
        if audioRouteManager.isConnected {
            return .green
        }
        if audioRouteManager.isDemoMode {
            return .orange
        }
        return .gray
    }

    private var statusHeadline: String {
        if audioRouteManager.isConnected {
            return "Connected • Audio Ready"
        }
        if audioRouteManager.isDemoMode {
            return "Demo Preview • Simulated Connection"
        }
        return "Waiting for FreeBuds 5i"
    }

    private func infoChip(icon: String, title: String, value: String) -> some View {
        VStack(spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .padding(.horizontal, 6)
        .background(Color.black.opacity(0.045), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        Color.gray.opacity(0.3).ignoresSafeArea()
        AirPodsPopupView()
            .environmentObject(AudioRouteManager())
    }
}
