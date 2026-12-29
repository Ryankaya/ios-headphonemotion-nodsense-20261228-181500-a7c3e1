import Foundation

enum PostureState: String, Codable {
    case good, warning, slouching
}

struct PostureSession: Identifiable, Codable {
    var id = UUID()
    let start: Date
    var duration: TimeInterval
    var goodSeconds: TimeInterval
    var alerts: Int

    var goodRatio: Double { duration > 0 ? goodSeconds / duration : 0 }
}
