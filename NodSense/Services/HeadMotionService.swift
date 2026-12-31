import AVFoundation
import CoreMotion
import Foundation

/// Abstraction over headphone motion so view models stay testable.
protocol HeadMotionProviding: AnyObject {
    var authorizationDenied: Bool { get }
    var isAvailable: Bool { get }
    var authorizationDescription: String { get }
    var audioOutputName: String { get }
    func start(onPose: @escaping @Sendable (HeadPose) -> Void,
               onConnection: @escaping @Sendable (Bool) -> Void,
               onError: @escaping @Sendable (Error) -> Void)
    func stop()
}

final class HeadMotionService: NSObject, HeadMotionProviding, CMHeadphoneMotionManagerDelegate {
    private let manager = CMHeadphoneMotionManager()
    private var onConnection: (@Sendable (Bool) -> Void)?

    var authorizationDenied: Bool {
        let s = CMHeadphoneMotionManager.authorizationStatus()
        return s == .denied || s == .restricted
    }

    var isAvailable: Bool { manager.isDeviceMotionAvailable }

    var audioOutputName: String {
        AVAudioSession.sharedInstance().currentRoute.outputs.map { "\($0.portName) (\($0.portType.rawValue))" }.joined(separator: ", ")
    }

    var authorizationDescription: String {
        switch CMHeadphoneMotionManager.authorizationStatus() {
        case .notDetermined: return "not asked yet"
        case .restricted: return "restricted"
        case .denied: return "denied"
        case .authorized: return "allowed"
        @unknown default: return "unknown"
        }
    }

    func start(onPose: @escaping @Sendable (HeadPose) -> Void,
               onConnection: @escaping @Sendable (Bool) -> Void,
               onError: @escaping @Sendable (Error) -> Void) {
        self.onConnection = onConnection
        // Make the headphones the live audio route; mixWithOthers keeps other audio untouched.
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        manager.delegate = self
        manager.startDeviceMotionUpdates(to: .main) { motion, error in
            if let error { onError(error); return }
            guard let motion else { return }
            let a = motion.attitude
            onPose(HeadPose(pitch: a.pitch, roll: a.roll, yaw: a.yaw, time: motion.timestamp))
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        manager.delegate = nil
        onConnection = nil
    }

    func headphoneMotionManagerDidConnect(_ manager: CMHeadphoneMotionManager) { onConnection?(true) }
    func headphoneMotionManagerDidDisconnect(_ manager: CMHeadphoneMotionManager) { onConnection?(false) }
}
