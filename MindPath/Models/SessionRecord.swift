import Foundation

// MARK: – SessionRecord

struct SessionRecord: Codable {

    enum Kind: Codable {
        case chat(duration: TimeInterval)
        case game(name: String, score: Int)
    }

    let id:   UUID
    let kind: Kind
    let date: Date

    init(kind: Kind, date: Date = .now) {
        self.id   = UUID()
        self.kind = kind
        self.date = date
    }
}

// MARK: – Persistence

extension SessionRecord {

    private static let key = "cbt_session_history"

    /// All recorded sessions, newest first.
    static var all: [SessionRecord] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let records = try? JSONDecoder().decode([SessionRecord].self, from: data)
        else { return [] }
        return records.sorted { $0.date > $1.date }
    }

    static func append(_ record: SessionRecord) {
        var current = all
        current.insert(record, at: 0)
        guard let data = try? JSONEncoder().encode(current) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func reset() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

// MARK: – Notification

extension Notification.Name {
    static let gameDone   = Notification.Name("MindPath.gameDone")
    static let launchGame = Notification.Name("MindPath.launchGame")
}
