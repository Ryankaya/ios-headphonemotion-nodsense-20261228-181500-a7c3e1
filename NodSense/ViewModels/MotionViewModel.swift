import Combine
import Foundation

/// Owns the headphone motion stream and publishes poses and recognised gestures to other view models.
@MainActor
final class MotionViewModel: ObservableObject {
    @Published private(set) var pose: HeadPose = .zero
    @Published private(set) var state: ConnectionState = .idle
    @Published private(set) var lastGesture: GestureEvent?
    @Published private(set) var errorMessage: String?

    let poseStream = PassthroughSubject<HeadPose, Never>()
    let gestureStream = PassthroughSubject<HeadGesture, Never>()

    private let service: HeadMotionProviding
    private var detector = GestureDetector()
    private var reference: HeadPose = .zero

    init(service: HeadMotionProviding = HeadMotionService()) {
        self.service = service
    }

    var isRunning: Bool { state == .streaming || state == .waitingForHeadphones }

    /// Pose relative to the calibrated reference (pitch/roll only; yaw is kept absolute for wrap handling).
    var relativePose: HeadPose {
        HeadPose(pitch: pose.pitch - reference.pitch, roll: pose.roll - reference.roll, yaw: pose.yaw - reference.yaw, time: pose.time)
    }

    func start() {
        guard !isRunning else { return }
        errorMessage = nil
        if service.authorizationDenied { state = .denied; return }
        guard service.isAvailable else { state = .unsupported; return }
        detector.reset()
        state = .waitingForHeadphones
        service.start(
            onPose: { [weak self] pose in Task { @MainActor in self?.handle(pose) } },
            onConnection: { [weak self] connected in
                Task { @MainActor in
                    guard let self, self.isRunning else { return }
                    self.state = connected ? self.state : .waitingForHeadphones
                }
            },
            onError: { [weak self] error in
                Task { @MainActor in self?.errorMessage = error.localizedDescription }
            })
    }

    func stop() {
        service.stop()
        state = .idle
    }

    func toggle() { isRunning ? stop() : start() }

    func calibrate() {
        reference = pose
        detector.reset()
        FeedbackService.shared.tap()
    }

    private func handle(_ raw: HeadPose) {
        guard isRunning else { return }
        state = .streaming
        pose = raw
        poseStream.send(raw)
        let rel = relativePose
        if let g = detector.ingest(HeadPose(pitch: rel.pitch, roll: rel.roll, yaw: raw.yaw, time: raw.time)) {
            lastGesture = GestureEvent(gesture: g, date: Date())
            gestureStream.send(g)
        }
    }
}
