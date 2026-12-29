import Foundation

enum Answer: String, Codable {
    case yes, no, skipped
}

struct Prompt: Identifiable, Codable, Hashable {
    var id = UUID()
    var text: String
    var isCustom: Bool = false
}

struct DecisionRecord: Identifiable, Codable {
    var id = UUID()
    let prompt: String
    let answer: Answer
    let date: Date
}

extension Prompt {
    static let builtIn: [Prompt] = [
        "Did you drink water in the last hour?",
        "Have you stood up and stretched recently?",
        "Is your shoulder relaxed right now?",
        "Are you ready to start a focus session?",
        "Did you get outside today?",
        "Is your jaw unclenched?",
        "Have you looked away from a screen for 20 seconds?",
        "Do you feel rested today?"
    ].map { Prompt(text: $0) }
}
