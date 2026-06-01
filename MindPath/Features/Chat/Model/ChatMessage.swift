import Foundation

// MARK: – ChatMessage

struct ChatMessage: Identifiable {
    enum Role { case user, assistant, typing }

    let id:                 UUID
    let role:               Role
    let text:               String
    let gameRecommendation: GameRecommendation?
    let timestamp:          Date

    init(role: Role,
         text: String,
         gameRecommendation: GameRecommendation? = nil) {
        self.id                 = UUID()
        self.role               = role
        self.text               = text
        self.gameRecommendation = gameRecommendation
        self.timestamp          = Date()
    }
}

// MARK: – GameRecommendation

struct GameRecommendation {
    let gameID: String

    var emoji: String {
        switch gameID {
        case "adhd":        return "🎯"
        case "panic_attack": return "🌊"
        case "anxiety":     return "🫁"
        default:            return "🎮"
        }
    }

    var title: String {
        switch gameID {
        case "adhd":        return "ADHD Training"
        case "panic_attack": return "Panic Attack Relief"
        case "anxiety":     return "Anxiety Grounding"
        default:            return "Mini-Game"
        }
    }

    var skill: String {
        switch gameID {
        case "adhd":        return "Attention regulation"
        case "panic_attack": return "5-4-3-2-1 grounding"
        case "anxiety":     return "4-7-8 breathing"
        default:            return "CBT technique"
        }
    }
}
