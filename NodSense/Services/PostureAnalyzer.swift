import Foundation

/// Classifies head pitch against a calibrated neutral and tracks sustained slouching.
struct PostureAnalyzer {
    var warningDegrees = 12.0
    var slouchDegrees = 20.0
    var alertAfter: TimeInterval = 8

    private(set) var neutralPitch = 0.0
    private var slouchStart: TimeInterval?
    private var alerted = false

    mutating func calibrate(to pose: HeadPose) {
        neutralPitch = pose.pitch; slouchStart = nil; alerted = false
    }

    /// Degrees the head is dropped forward of neutral (negative = looking up).
    func droop(for pose: HeadPose) -> Double { (neutralPitch - pose.pitch) * 180 / .pi }

    func state(for pose: HeadPose) -> PostureState {
        let d = droop(for: pose)
        if d >= slouchDegrees { return .slouching }
        if d >= warningDegrees { return .warning }
        return .good
    }

    /// Returns true once per slouch episode when it has lasted `alertAfter` seconds.
    mutating func shouldAlert(state: PostureState, at time: TimeInterval) -> Bool {
        guard state == .slouching else { slouchStart = nil; alerted = false; return false }
        if slouchStart == nil { slouchStart = time }
        if !alerted, let s = slouchStart, time - s >= alertAfter { alerted = true; return true }
        return false
    }
}
