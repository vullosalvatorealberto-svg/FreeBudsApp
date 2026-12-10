import ActivityKit
import AVFoundation
import Combine
import MediaPlayer
import SwiftUI
import UIKit

/// Monitors `AVAudioSession` routes, system volume, and iPhone battery status using public iOS APIs,
/// and manages the AirPods-style popup plus the Dynamic Island Live Activity.
@MainActor
final class AudioRouteManager: ObservableObject {
    @Published var isConnected: Bool = false
    @Published var isDemoMode: Bool = false
    @Published var deviceName: String = "HUAWEI FreeBuds 5i"
    @Published var connectionProfile: String = "Disconnected"
    @Published var detectedOutputs: [RouteOutputInfo] = []
    @Published var otherBluetoothDeviceName: String?
    @Published var systemVolume: Float = 0.5
    @Published var iPhoneBatteryPercent: Int?
    @Published var iPhoneBatteryStateLabel: String = "Unknown"
    @Published var lastEventDescription: String = "Monitoring audio routes..."
    @Published var showPopup: Bool = false
    @Published var isLiveActivityActive: Bool = false
    @Published var liveActivityStatusMessage: String?
    @Published var isPlaying: Bool = false
    @Published var showHuaweiAppNotInstalledAlert: Bool = false

    struct RouteOutputInfo: Identifiable, Hashable {
        let id: String
        let name: String
        let portTypeLabel: String
        let isBluetooth: Bool
        let matchesFreeBuds: Bool
    }

    private let matchKeywords = ["freebuds", "huawei"]
    private let bluetoothPortTypes: Set<AVAudioSession.Port> = [
        .bluetoothA2DP,
        .bluetoothHFP,
        .bluetoothLE
    ]

    private var cancellables = Set<AnyCancellable>()
    private var currentActivity: Activity<BudsAttributes>?
    private var hasPresentedPopupForCurrentConnection: Bool = false
    private var settledCheckTask: Task<Void, Never>?

    private var isAutoPopupEnabled: Bool {
        UserDefaults.standard.object(forKey: "autoPopupOnConnect") as? Bool ?? true
    }

    init(launchInDemoPopup: Bool = CommandLine.arguments.contains("--demo-popup")) {
        configureAudioSession()
        setupObservers()
        refreshBatteryState()
        syncExistingLiveActivities()
        refreshRouteState(triggerPopupOnConnect: true)
        scheduleSettledRouteCheck()

        if launchInDemoPopup && !isConnected {
            isDemoMode = true
            deviceName = "HUAWEI FreeBuds 5i"
            connectionProfile = "Bluetooth A2DP (Demo)"
            lastEventDescription = "Demo Mode launched via --demo-popup at \(formattedTime())"
            showPopup = true
        }
    }

    // MARK: - Public Actions

    func triggerDemoPopup() {
        isDemoMode = true
        deviceName = "HUAWEI FreeBuds 5i"
        connectionProfile = "Bluetooth A2DP (Demo)"
        lastEventDescription = "Demo Mode activated at \(formattedTime())"

        withAnimation(.spring(response: 0.48, dampingFraction: 0.82)) {
            showPopup = true
        }

        if isLiveActivityActive {
            Task {
                await updateLiveActivity()
            }
        }
    }

    func stopDemoMode() {
        isDemoMode = false
        lastEventDescription = "Demo Mode stopped at \(formattedTime())"
        refreshRouteState(triggerPopupOnConnect: false)

        if !isConnected {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.88)) {
                showPopup = false
            }
        }

        if isLiveActivityActive {
            Task {
                await updateLiveActivity()
            }
        }
    }

    func presentPopupManually() {
        withAnimation(.spring(response: 0.48, dampingFraction: 0.82)) {
            showPopup = true
        }
    }

    func dismissPopup() {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.9)) {
            showPopup = false
        }
    }

    func refreshNow() {
        refreshBatteryState()
        refreshRouteState(triggerPopupOnConnect: false)
    }

    func handleAppDidBecomeActive() {
        configureAudioSession()
        refreshBatteryState()
        refreshRouteState(triggerPopupOnConnect: true)
        scheduleSettledRouteCheck()
    }

    func toggleLiveActivity() {
        if isLiveActivityActive {
            Task {
                await stopLiveActivity()
            }
        } else {
            startLiveActivity()
        }
    }

    // MARK: - Media Playback & HUAWEI App Shortcut

    func togglePlayPause() {
        let player = MPMusicPlayerController.systemMusicPlayer
        if player.playbackState == .playing {
            player.pause()
            isPlaying = false
            lastEventDescription = "Playback paused at \(formattedTime())"
        } else {
            player.play()
            if player.playbackState == .playing {
                isPlaying = true
            } else if isDemoMode {
                isPlaying.toggle()
            } else {
                isPlaying = true
            }
            lastEventDescription = "Playback toggled at \(formattedTime())"
        }
    }

    func skipToPreviousTrack() {
        MPMusicPlayerController.systemMusicPlayer.skipToPreviousItem()
        lastEventDescription = "Previous track requested at \(formattedTime())"
    }

    func skipToNextTrack() {
        MPMusicPlayerController.systemMusicPlayer.skipToNextItem()
        lastEventDescription = "Next track requested at \(formattedTime())"
    }

    func openHuaweiAudioConnect() {
        let candidateSchemes = [
            "huaweiaudioconnect://",
            "huaweilife://"
        ]

        for scheme in candidateSchemes {
            if let url = URL(string: scheme), UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url)
                lastEventDescription = "Opened HUAWEI companion app (\(scheme))"
                return
            }
        }

        showHuaweiAppNotInstalledAlert = true
    }

    func openHuaweiAudioConnectAppStore() {
        guard let url = URL(string: "https://apps.apple.com/search?term=HUAWEI%20Audio%20Connect") else {
            return
        }
        UIApplication.shared.open(url)
    }

    func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            liveActivityStatusMessage = "Live Activities are disabled in iOS Settings for BudsIsland."
            return
        }

        if let existing = currentActivity ?? Activity<BudsAttributes>.activities.first {
            currentActivity = existing
            isLiveActivityActive = true
            Task {
                await updateLiveActivity()
            }
            return
        }

        let attributes = BudsAttributes(
            deviceName: activeDisplayName,
            modelBadge: "5i"
        )
        let content = ActivityContent(state: makeContentState(), staleDate: nil)

        do {
            let activity = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            currentActivity = activity
            isLiveActivityActive = true
            liveActivityStatusMessage = "Dynamic Island Live Activity active."
        } catch {
            liveActivityStatusMessage = "Could not start Live Activity: \(error.localizedDescription)"
        }
    }

    func updateLiveActivity() async {
        guard let activity = currentActivity ?? Activity<BudsAttributes>.activities.first else {
            isLiveActivityActive = false
            return
        }
        currentActivity = activity
        let content = ActivityContent(state: makeContentState(), staleDate: nil)
        await activity.update(content)
        isLiveActivityActive = true
    }

    func stopLiveActivity() async {
        let activities = Activity<BudsAttributes>.activities
        let finalContent = ActivityContent(state: makeContentState(), staleDate: nil)

        for activity in activities {
            await activity.end(finalContent, dismissalPolicy: .immediate)
        }

        currentActivity = nil
        isLiveActivityActive = false
        liveActivityStatusMessage = "Dynamic Island Live Activity stopped."
    }

    // MARK: - Computed Helpers

    var isEffectivelyActive: Bool {
        isConnected || isDemoMode
    }

    var activeDisplayName: String {
        isConnected ? deviceName : "HUAWEI FreeBuds 5i"
    }

    var systemVolumePercent: Int {
        Int((systemVolume * 100).rounded())
    }

    var areLiveActivitiesSupported: Bool {
        ActivityAuthorizationInfo().areActivitiesEnabled
    }

    // MARK: - Audio Session & Observers

    private func configureAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            // Passive ambient category with mixWithOthers observes Bluetooth route changes
            // without interrupting active music or requiring microphone permissions.
            try session.setCategory(.ambient, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            lastEventDescription = "Audio session setup warning: \(error.localizedDescription)"
        }
        systemVolume = session.outputVolume
    }

    private func setupObservers() {
        let session = AVAudioSession.sharedInstance()
        UIDevice.current.isBatteryMonitoringEnabled = true

        NotificationCenter.default
            .publisher(for: AVAudioSession.routeChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] notification in
                self?.handleRouteChange(notification)
            }
            .store(in: &cancellables)

        NotificationCenter.default
            .publisher(for: UIApplication.didBecomeActiveNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.handleAppDidBecomeActive()
            }
            .store(in: &cancellables)

        NotificationCenter.default
            .publisher(for: AVAudioSession.mediaServicesWereResetNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.configureAudioSession()
                self?.refreshRouteState(triggerPopupOnConnect: false)
            }
            .store(in: &cancellables)

        NotificationCenter.default
            .publisher(for: UIDevice.batteryLevelDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshBatteryState()
            }
            .store(in: &cancellables)

        NotificationCenter.default
            .publisher(for: UIDevice.batteryStateDidChangeNotification)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.refreshBatteryState()
            }
            .store(in: &cancellables)

        session
            .publisher(for: \.outputVolume)
            .receive(on: RunLoop.main)
            .sink { [weak self] newVolume in
                guard let self else { return }
                self.systemVolume = newVolume
                if self.isLiveActivityActive {
                    Task {
                        await self.updateLiveActivity()
                    }
                }
            }
            .store(in: &cancellables)

        let systemPlayer = MPMusicPlayerController.systemMusicPlayer
        systemPlayer.beginGeneratingPlaybackNotifications()
        isPlaying = (systemPlayer.playbackState == .playing)

        NotificationCenter.default
            .publisher(for: .MPMusicPlayerControllerPlaybackStateDidChange, object: systemPlayer)
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.isPlaying = (MPMusicPlayerController.systemMusicPlayer.playbackState == .playing)
            }
            .store(in: &cancellables)
    }

    private func handleRouteChange(_ notification: Notification) {
        let reasonValue = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
        let reason = reasonValue.flatMap(AVAudioSession.RouteChangeReason.init(rawValue:))

        let shouldAutoPopup = (reason == .newDeviceAvailable)
        refreshRouteState(triggerPopupOnConnect: shouldAutoPopup)

        if let reason {
            switch reason {
            case .newDeviceAvailable:
                lastEventDescription = "New audio device connected at \(formattedTime())"
            case .oldDeviceUnavailable:
                lastEventDescription = "Audio device disconnected at \(formattedTime())"
            case .categoryChange:
                lastEventDescription = "Audio route category updated at \(formattedTime())"
            default:
                lastEventDescription = "Audio route updated at \(formattedTime())"
            }
        }
    }

    private func scheduleSettledRouteCheck() {
        settledCheckTask?.cancel()
        settledCheckTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(400))
            guard !Task.isCancelled else { return }
            self?.refreshRouteState(triggerPopupOnConnect: true)
        }
    }

    private func refreshRouteState(triggerPopupOnConnect: Bool) {
        let session = AVAudioSession.sharedInstance()
        let outputs = session.currentRoute.outputs
        let inputs = session.availableInputs ?? []
        systemVolume = session.outputVolume

        let mappedOutputs = outputs.map { output -> RouteOutputInfo in
            let isBT = bluetoothPortTypes.contains(output.portType)
            let normalizedName = output.portName.lowercased()
            let matches = isBT && matchKeywords.contains { normalizedName.contains($0) }
            return RouteOutputInfo(
                id: "\(output.uid)-\(output.portType.rawValue)",
                name: output.portName,
                portTypeLabel: label(for: output.portType),
                isBluetooth: isBT,
                matchesFreeBuds: matches
            )
        }
        detectedOutputs = mappedOutputs

        let matchedOutput = outputs.first { output in
            bluetoothPortTypes.contains(output.portType) &&
            matchKeywords.contains { output.portName.lowercased().contains($0) }
        }
        let matchedInput = inputs.first { input in
            bluetoothPortTypes.contains(input.portType) &&
            matchKeywords.contains { input.portName.lowercased().contains($0) }
        }

        if let matched = matchedOutput ?? matchedInput {
            isConnected = true
            isDemoMode = false
            deviceName = matched.portName
            connectionProfile = label(for: matched.portType)
            otherBluetoothDeviceName = nil

            if triggerPopupOnConnect && !hasPresentedPopupForCurrentConnection && isAutoPopupEnabled {
                hasPresentedPopupForCurrentConnection = true
                lastEventDescription = "FreeBuds detected on route at \(formattedTime())"

                let haptic = UIImpactFeedbackGenerator(style: .medium)
                haptic.prepare()
                haptic.impactOccurred()

                withAnimation(.spring(response: 0.48, dampingFraction: 0.82)) {
                    showPopup = true
                }

                if !isLiveActivityActive && areLiveActivitiesSupported {
                    startLiveActivity()
                }
            }
        } else {
            isConnected = false
            hasPresentedPopupForCurrentConnection = false
            otherBluetoothDeviceName = mappedOutputs.first(where: { $0.isBluetooth })?.name

            if isDemoMode {
                deviceName = "HUAWEI FreeBuds 5i"
                connectionProfile = "Bluetooth A2DP (Demo)"
            } else {
                deviceName = "HUAWEI FreeBuds 5i"
                connectionProfile = mappedOutputs.first?.portTypeLabel ?? "Speaker / Disconnected"
            }
        }

        if isLiveActivityActive {
            Task {
                await updateLiveActivity()
            }
        }
    }

    private func refreshBatteryState() {
        let device = UIDevice.current
        if device.batteryLevel >= 0 {
            iPhoneBatteryPercent = Int((device.batteryLevel * 100).rounded())
        } else {
            iPhoneBatteryPercent = nil
        }

        switch device.batteryState {
        case .charging:
            iPhoneBatteryStateLabel = "Charging"
        case .full:
            iPhoneBatteryStateLabel = "Full"
        case .unplugged:
            iPhoneBatteryStateLabel = "On Battery"
        case .unknown:
            iPhoneBatteryStateLabel = "Unavailable"
        @unknown default:
            iPhoneBatteryStateLabel = "Unknown"
        }
    }

    private func syncExistingLiveActivities() {
        if let existing = Activity<BudsAttributes>.activities.first {
            currentActivity = existing
            isLiveActivityActive = true
        }
    }

    private func makeContentState() -> BudsAttributes.ContentState {
        let audioMode: String
        if isConnected {
            audioMode = "Audio Ready"
        } else if isDemoMode {
            audioMode = "Demo Preview"
        } else {
            audioMode = "Standby"
        }

        return BudsAttributes.ContentState(
            isConnected: isConnected,
            isDemoMode: isDemoMode,
            connectionProfile: connectionProfile,
            audioModeLabel: audioMode,
            outputVolumePercent: systemVolumePercent,
            updatedAt: .now
        )
    }

    private func label(for portType: AVAudioSession.Port) -> String {
        switch portType {
        case .bluetoothA2DP:
            return "Bluetooth A2DP"
        case .bluetoothHFP:
            return "Bluetooth HFP"
        case .bluetoothLE:
            return "Bluetooth LE"
        case .builtInSpeaker:
            return "iPhone Speaker"
        case .builtInReceiver:
            return "iPhone Receiver"
        case .headphones:
            return "Wired Headphones"
        case .airPlay:
            return "AirPlay"
        case .carAudio:
            return "CarPlay Audio"
        default:
            return portType.rawValue
        }
    }

    private func formattedTime() -> String {
        Date.now.formatted(date: .omitted, time: .shortened)
    }
}
