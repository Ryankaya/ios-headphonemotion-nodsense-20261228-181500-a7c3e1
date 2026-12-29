import Foundation

/// Head orientation in radians, as reported by the headphones' motion sensors.
struct HeadPose: Equatable {
    var pitch: Double
    var roll: Double
    var yaw: Double
    var time: TimeInterval

    static let zero = HeadPose(pitch: 0, roll: 0, yaw: 0, time: 0)

    var pitchDegrees: Double { pitch * 180 / .pi }
    var rollDegrees: Double { roll * 180 / .pi }
    var yawDegrees: Double { yaw * 180 / .pi }
}

enum ConnectionState: Equatable {
    case unsupported
    case denied
    case idle
    case waitingForHeadphones
    case streaming
}
