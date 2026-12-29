import Foundation

/// Pure, deterministic head-gesture recogniser working on a sliding window of poses.
/// Nod = pitch oscillation, shake = yaw oscillation, tilt = held roll past a threshold.
struct GestureDetector {
    struct Config {
        var window: TimeInterval = 1.3
        var nodRange = 0.28          // rad (~16°)
        var shakeRange = 0.38        // rad (~22°)
        var hysteresis = 0.06
        var minReversals = 2
        var dominance = 0.6          // off-axis motion must stay below this fraction
        var tiltOn = 0.42
        var tiltOff = 0.2
        var cooldown: TimeInterval = 0.9
    }

    private struct Sample { let t: Double; let pitch: Double; let yaw: Double }

    var config = Config()
    private var samples: [Sample] = []
    private var lastRawYaw: Double?
    private var unwrappedYaw = 0.0
    private var lastFire = -Double.infinity
    private var tilted = false

    mutating func reset() {
        samples.removeAll(); lastRawYaw = nil; unwrappedYaw = 0; tilted = false
    }

    mutating func ingest(_ pose: HeadPose) -> HeadGesture? {
        if let last = lastRawYaw {
            var d = pose.yaw - last
            if d > .pi { d -= 2 * .pi } else if d < -.pi { d += 2 * .pi }
            unwrappedYaw += d
        }
        lastRawYaw = pose.yaw
        samples.append(Sample(t: pose.time, pitch: pose.pitch, yaw: unwrappedYaw))
        samples.removeAll { pose.time - $0.t > config.window }

        // Tilt uses hysteresis so a held tilt fires once.
        if abs(pose.roll) < config.tiltOff { tilted = false }
        guard pose.time - lastFire > config.cooldown else { return nil }

        if !tilted, abs(pose.roll) > config.tiltOn {
            tilted = true
            return fire(pose.roll > 0 ? .tiltRight : .tiltLeft, at: pose.time)
        }

        guard samples.count > 8 else { return nil }
        let p = Self.analyze(samples.map(\.pitch), hysteresis: config.hysteresis)
        let y = Self.analyze(samples.map(\.yaw), hysteresis: config.hysteresis)

        if p.range >= config.nodRange, p.reversals >= config.minReversals, y.range < p.range * config.dominance {
            return fire(.nod, at: pose.time)
        }
        if y.range >= config.shakeRange, y.reversals >= config.minReversals, p.range < y.range * config.dominance {
            return fire(.shake, at: pose.time)
        }
        return nil
    }

    private mutating func fire(_ g: HeadGesture, at t: Double) -> HeadGesture {
        lastFire = t
        samples.removeAll()
        return g
    }

    /// Range and number of direction reversals larger than `hysteresis`.
    static func analyze(_ values: [Double], hysteresis h: Double) -> (range: Double, reversals: Int) {
        guard let first = values.first, let lo = values.min(), let hi = values.max() else { return (0, 0) }
        var extreme = first
        var dir = 0
        var reversals = 0
        for v in values.dropFirst() {
            switch dir {
            case 0:
                if v - extreme > h { dir = 1; extreme = v } else if extreme - v > h { dir = -1; extreme = v }
            case 1:
                if v > extreme { extreme = v } else if extreme - v > h { dir = -1; extreme = v; reversals += 1 }
            default:
                if v < extreme { extreme = v } else if v - extreme > h { dir = 1; extreme = v; reversals += 1 }
            }
        }
        return (hi - lo, reversals)
    }
}
