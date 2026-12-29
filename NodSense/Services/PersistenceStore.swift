import Foundation

/// Small JSON-in-UserDefaults store.
final class PersistenceStore {
    static let shared = PersistenceStore()
    private let defaults: UserDefaults
    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    func load<T: Decodable>(_ key: String, default value: T) -> T {
        guard let data = defaults.data(forKey: key),
              let v = try? JSONDecoder().decode(T.self, from: data) else { return value }
        return v
    }

    func save<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) { defaults.set(data, forKey: key) }
    }
}
