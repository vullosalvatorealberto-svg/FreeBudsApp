import ActivityKit
import Foundation

/// Shared Live Activity attributes compiled into both the main app and the Widget Extension.
public struct BudsAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var isConnected: Bool
        public var isDemoMode: Bool
        public var connectionProfile: String
        public var audioModeLabel: String
        public var outputVolumePercent: Int
        public var updatedAt: Date

        public init(
            isConnected: Bool,
            isDemoMode: Bool,
            connectionProfile: String,
            audioModeLabel: String,
            outputVolumePercent: Int,
            updatedAt: Date = .now
        ) {
            self.isConnected = isConnected
            self.isDemoMode = isDemoMode
            self.connectionProfile = connectionProfile
            self.audioModeLabel = audioModeLabel
            self.outputVolumePercent = outputVolumePercent
            self.updatedAt = updatedAt
        }
    }

    public var deviceName: String
    public var modelBadge: String

    public init(deviceName: String, modelBadge: String = "5i") {
        self.deviceName = deviceName
        self.modelBadge = modelBadge
    }
}
