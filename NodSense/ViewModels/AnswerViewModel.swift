import Combine
import Foundation

/// Hands-free yes/no deck: questions are spoken, nod = yes, shake = no, tilt = skip.
@MainActor
final class AnswerViewModel: ObservableObject {
    @Published private(set) var prompts: [Prompt]
    @Published private(set) var index = 0
    @Published private(set) var history: [DecisionRecord]
    @Published var newPromptText = ""
    @Published var speaksPrompts: Bool { didSet { PersistenceStore.shared.save(speaksPrompts, key: Keys.speak) } }
    @Published private(set) var flash: Answer?

    private enum Keys {
        static let custom = "nodsense.customPrompts"
        static let history = "nodsense.decisions"
        static let speak = "nodsense.speak"
    }

    private let store = PersistenceStore.shared
    private var cancellable: AnyCancellable?
    private var listening = false

    init() {
        let custom: [Prompt] = PersistenceStore.shared.load(Keys.custom, default: [])
        prompts = Prompt.builtIn + custom
        history = PersistenceStore.shared.load(Keys.history, default: [])
        speaksPrompts = PersistenceStore.shared.load(Keys.speak, default: true)
    }

    var current: Prompt? { prompts.isEmpty ? nil : prompts[index % prompts.count] }
    var yesCount: Int { history.filter { $0.answer == .yes }.count }
    var noCount: Int { history.filter { $0.answer == .no }.count }

    func attach(to motion: MotionViewModel) {
        cancellable = motion.gestureStream.sink { [weak self] g in self?.handle(g) }
    }

    func setListening(_ on: Bool) {
        listening = on
        if on { speakCurrent() } else { FeedbackService.shared.stopSpeaking() }
    }

    func answer(_ answer: Answer) {
        guard let prompt = current else { return }
        history.insert(DecisionRecord(prompt: prompt.text, answer: answer, date: Date()), at: 0)
        history = Array(history.prefix(200))
        store.save(history, key: Keys.history)
        flash = answer
        answer == .skipped ? FeedbackService.shared.tap() : FeedbackService.shared.success()
        index = (index + 1) % max(prompts.count, 1)
        Task {
            try? await Task.sleep(nanoseconds: 700_000_000)
            flash = nil
            if listening { speakCurrent() }
        }
    }

    func addPrompt() {
        let text = newPromptText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        prompts.append(Prompt(text: text.hasSuffix("?") ? text : text + "?", isCustom: true))
        newPromptText = ""
        persistCustom()
    }

    func deletePrompts(at offsets: IndexSet) {
        let removable = offsets.filter { prompts[$0].isCustom }
        for i in removable.sorted(by: >) { prompts.remove(at: i) }
        index = 0
        persistCustom()
    }

    func clearHistory() {
        history = []
        store.save(history, key: Keys.history)
    }

    private func handle(_ g: HeadGesture) {
        guard listening else { return }
        switch g {
        case .nod: answer(.yes)
        case .shake: answer(.no)
        case .tiltLeft, .tiltRight: answer(.skipped)
        }
    }

    private func speakCurrent() {
        guard speaksPrompts, let p = current else { return }
        FeedbackService.shared.speak(p.text)
    }

    private func persistCustom() {
        store.save(prompts.filter(\.isCustom), key: Keys.custom)
    }
}
