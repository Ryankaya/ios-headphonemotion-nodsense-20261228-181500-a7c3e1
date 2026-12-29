import Foundation

enum HeadGesture: String, Codable, CaseIterable {
    case nod, shake, tiltLeft, tiltRight

    var title: String {
        switch self {
        case .nod: return "Nod"
        case .shake: return "Shake"
        case .tiltLeft: return "Tilt left"
        case .tiltRight: return "Tilt right"
        }
    }

    var symbol: String {
        switch self {
        case .nod: return "arrow.up.and.down"
        case .shake: return "arrow.left.and.right"
        case .tiltLeft: return "arrow.counterclockwise"
        case .tiltRight: return "arrow.clockwise"
        }
    }
}

struct GestureEvent: Identifiable, Equatable {
    let id = UUID()
    let gesture: HeadGesture
    let date: Date
}
