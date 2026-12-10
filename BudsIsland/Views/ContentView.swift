import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var audioRouteManager: AudioRouteManager
    @AppStorage("autoPopupOnConnect") private var autoPopupOnConnect: Bool = true

    var body: some View {
        ZStack {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 18) {
                        heroCard
                        controlsCard
                        audioControlsCard
                        liveActivityCard
                        diagnosticsCard
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .background(Color(.systemGroupedBackground))
                .navigationTitle("BudsIsland")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            audioRouteManager.refreshNow()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                        }
                        .accessibilityLabel("Refresh audio route")
                    }
                }
            }

            if audioRouteManager.showPopup {
                Color.black.opacity(0.32)
                    .ignoresSafeArea()
                    .transition(.opacity)
                    .onTapGesture {
                        audioRouteManager.dismissPopup()
                    }
                    .zIndex(1)

                VStack {
                    Spacer()
                    AirPodsPopupView()
                }
                .ignoresSafeArea(edges: .bottom)
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(2)
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.84), value: audioRouteManager.showPopup)
        .alert(
            "HUAWEI Audio Connect non trovata",
            isPresented: $audioRouteManager.showHuaweiAppNotInstalledAlert
        ) {
            Button("Apri App Store") {
                audioRouteManager.openHuaweiAudioConnectAppStore()
            }
            Button("Annulla", role: .cancel) {}
        } message: {
            Text("Installa HUAWEI Audio Connect dall'App Store per configurare ANC, modalità trasparenza ed effetti sonori delle FreeBuds 5i.")
        }
    }

    // MARK: - Sections

    private var heroCard: some View {
        VStack(spacing: 14) {
            BudsGraphicView(
                isActive: audioRouteManager.isConnected,
                isDemo: audioRouteManager.isDemoMode,
                size: 108
            )

            VStack(spacing: 4) {
                Text(audioRouteManager.activeDisplayName)
                    .font(.title3.weight(.bold))

                HStack(spacing: 6) {
                    Circle()
                        .fill(statusColor)
                        .frame(width: 8, height: 8)
                    Text(statusText)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if let otherDevice = audioRouteManager.otherBluetoothDeviceName, !audioRouteManager.isConnected {
                Label("Other Bluetooth audio active: \(otherDevice)", systemImage: "headphones")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(.secondarySystemGroupedBackground), in: Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .padding(.horizontal, 16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var controlsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("AirPods-Style Popup")
                .font(.headline)

            Text("Automatically appears when HUAWEI FreeBuds connect, or use Demo Mode to preview the animation anytime.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Toggle("Popup automatico all'apertura del case", isOn: $autoPopupOnConnect)
                .font(.subheadline.weight(.medium))
                .tint(.accentColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            HStack(spacing: 10) {
                Button {
                    audioRouteManager.triggerDemoPopup()
                } label: {
                    Label("Test Popup / Demo Mode", systemImage: "sparkles")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .foregroundStyle(.white)
                }

                if audioRouteManager.isDemoMode {
                    Button {
                        audioRouteManager.stopDemoMode()
                    } label: {
                        Text("Exit Demo")
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 13)
                            .background(Color.orange.opacity(0.16), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .foregroundStyle(.orange)
                    }
                }
            }

            if audioRouteManager.isConnected && !audioRouteManager.showPopup {
                Button {
                    audioRouteManager.presentPopupManually()
                } label: {
                    Label("Open Connection Card", systemImage: "rectangle.bottomthird.inset.filled")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var audioControlsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Audio & Playback Controls")
                    .font(.headline)
                Spacer()
                AudioRoutePickerView(tintColor: .label, activeTintColor: .systemBlue)
                    .frame(width: 28, height: 28)
            }

            HStack(spacing: 18) {
                Button {
                    audioRouteManager.skipToPreviousTrack()
                } label: {
                    Image(systemName: "backward.fill")
                        .font(.title3)
                        .frame(width: 40, height: 40)
                }

                Button {
                    audioRouteManager.togglePlayPause()
                } label: {
                    Image(systemName: audioRouteManager.isPlaying ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .frame(width: 48, height: 48)
                        .background(Color(.tertiarySystemFill), in: Circle())
                }

                Button {
                    audioRouteManager.skipToNextTrack()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.title3)
                        .frame(width: 40, height: 40)
                }
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)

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

            Button {
                audioRouteManager.openHuaweiAudioConnect()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "waveform.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.blue)
                        .frame(width: 34, height: 34)
                        .background(Color.blue.opacity(0.14), in: RoundedRectangle(cornerRadius: 10, style: .continuous))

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
                        .foregroundStyle(.secondary)
                }
                .padding(10)
                .background(Color(.tertiarySystemFill), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var liveActivityCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Dynamic Island", systemImage: "platter.filled.top.iphone")
                    .font(.headline)

                Spacer()

                Text(audioRouteManager.isLiveActivityActive ? "Active" : "Idle")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(audioRouteManager.isLiveActivityActive ? .green : .secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        (audioRouteManager.isLiveActivityActive ? Color.green : Color.gray).opacity(0.14),
                        in: Capsule()
                    )
            }

            Text("Pin your FreeBuds 5i status to the iPhone 15 Dynamic Island and Lock Screen.")
                .font(.caption)
                .foregroundStyle(.secondary)

            Button {
                audioRouteManager.toggleLiveActivity()
            } label: {
                Label(
                    audioRouteManager.isLiveActivityActive
                        ? "Stop Live Activity"
                        : "Start Live Activity",
                    systemImage: audioRouteManager.isLiveActivityActive
                        ? "xmark.circle.fill"
                        : "play.circle.fill"
                )
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    audioRouteManager.isLiveActivityActive
                        ? Color.red.opacity(0.14)
                        : Color.primary.opacity(0.08),
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
                .foregroundStyle(audioRouteManager.isLiveActivityActive ? .red : .primary)
            }

            if let message = audioRouteManager.liveActivityStatusMessage {
                Text(message)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private var diagnosticsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Audio Route & System Info")
                .font(.headline)

            VStack(spacing: 8) {
                diagnosticRow(label: "Active Profile", value: audioRouteManager.connectionProfile)
                diagnosticRow(label: "System Volume", value: "\(audioRouteManager.systemVolumePercent)%")
                diagnosticRow(
                    label: "iPhone Battery",
                    value: audioRouteManager.iPhoneBatteryPercent.map { "\($0)% (\(audioRouteManager.iPhoneBatteryStateLabel))" }
                        ?? audioRouteManager.iPhoneBatteryStateLabel
                )
                diagnosticRow(
                    label: "Live Activities",
                    value: audioRouteManager.areLiveActivitiesSupported ? "Enabled" : "Disabled"
                )
            }

            Divider()

            Text("Current AVAudioSession Outputs")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            if audioRouteManager.detectedOutputs.isEmpty {
                Text("No active audio outputs reported.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(audioRouteManager.detectedOutputs) { output in
                    HStack {
                        Image(systemName: output.isBluetooth ? "wave.3.right" : "speaker.wave.2")
                            .foregroundStyle(output.matchesFreeBuds ? .green : .secondary)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(output.name)
                                .font(.caption.weight(.medium))
                            Text(output.portTypeLabel)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if output.matchesFreeBuds {
                            Text("Matched")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.green)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            Text("Note: iOS public APIs expose Bluetooth route state, system volume, and iPhone battery, while third-party earbud battery levels are restricted by the OS.")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.top, 2)

            Text(audioRouteManager.lastEventDescription)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func diagnosticRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.caption.weight(.semibold))
        }
    }

    private var statusColor: Color {
        if audioRouteManager.isConnected {
            return .green
        }
        if audioRouteManager.isDemoMode {
            return .orange
        }
        return .gray
    }

    private var statusText: String {
        if audioRouteManager.isConnected {
            return "Connected via \(audioRouteManager.connectionProfile)"
        }
        if audioRouteManager.isDemoMode {
            return "Demo Mode Active"
        }
        return "Disconnected • Listening for FreeBuds"
    }
}

#Preview {
    ContentView()
        .environmentObject(AudioRouteManager())
}
