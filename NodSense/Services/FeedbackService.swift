import AVFoundation
import UIKit

/// Haptics and spoken prompts so the app works eyes-free through the headphones.
@MainActor
final class FeedbackService {
    static let shared = FeedbackService()
    private let synth = AVSpeechSynthesizer()

    func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    func warning() { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    func tap() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }

    func speak(_ text: String) {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        synth.stopSpeaking(at: .immediate)
        synth.speak(AVSpeechUtterance(string: text))
    }

    func stopSpeaking() { synth.stopSpeaking(at: .immediate) }
}
