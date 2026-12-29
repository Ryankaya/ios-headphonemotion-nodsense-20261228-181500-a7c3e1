import Combine
import Foundation

/// Neck-posture coach: tracks forward head droop against a calibrated neutral and nudges on sustained slouching.
@MainActor
final class PostureViewModel: ObservableObject {
    @Published private(set) var state: PostureState = .good
    @Published private(set) var droopDegrees = 0.0
    @Published private(set) var isCoaching = false
    @Published private(set) var elapsed: TimeInterval = 0
    @Published private(set) var goodSeconds: TimeInterval = 0
    @Published private(set) var alerts = 0
    @Published private(set) var sessions: [PostureSession]

    private var analyzer = PostureAnalyzer()
    private var cancellable: AnyCancellable?
    private var lastTime: TimeInterval?
    private var startDate = Date()
    private weak var motion: MotionViewModel?
    private static let key = "nodsense.postureSessions"

    init() {
        sessions = PersistenceStore.shared.load(Self.key, default: [])
    }

    var goodRatio: Double { elapsed > 0 ? goodSeconds / elapsed : 1 }

    func attach(to motion: MotionViewModel) {
        self.motion = motion
        cancellable = motion.poseStream.sink { [weak self] in self?.ingest($0) }
    }

    func startCoaching() {
        guard let motion else { return }
        motion.start()
        analyzer.calibrate(to: motion.pose)
        elapsed = 0; goodSeconds = 0; alerts = 0; lastTime = nil
        startDate = Date()
        isCoaching = true
    }

    func stopCoaching() {
        guard isCoaching else { return }
        isCoaching = false
        if elapsed > 5 {
            sessions.insert(PostureSession(start: startDate, duration: elapsed, goodSeconds: goodSeconds, alerts: alerts), at: 0)
            sessions = Array(sessions.prefix(30))
            PersistenceStore.shared.save(sessions, key: Self.key)
        }
    }

    /// Re-capture the neutral position (sit tall, look ahead, then call this).
    func recalibrate() {
        guard let motion else { return }
        analyzer.calibrate(to: motion.pose)
        FeedbackService.shared.tap()
    }

    private func ingest(_ pose: HeadPose) {
        guard isCoaching else { return }
        droopDegrees = analyzer.droop(for: pose)
        let s = analyzer.state(for: pose)
        state = s
        if let last = lastTime {
            let dt = min(pose.time - last, 0.5)
            elapsed += dt
            if s == .good { goodSeconds += dt }
        }
        lastTime = pose.time
        if analyzer.shouldAlert(state: s, at: pose.time) {
            alerts += 1
            FeedbackService.shared.warning()
            FeedbackService.shared.speak("Lift your chin and relax your neck.")
        }
    }
}
