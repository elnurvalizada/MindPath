import Foundation
import os.log

@MainActor
final class ChatViewModel {

    // MARK: – State

    private(set) var messages: [ChatMessage] = []
    private(set) var isCrisis = false
    var onUpdate: (() -> Void)?

    private let service   = GeminiService()
    private var isSending = false

    // MARK: – Init

    init() {
        messages = [
            ChatMessage(
                role: .assistant,
                text: "Hi! I'm your MindPath companion 💙\n\nHow are you feeling right now? Describe what's on your mind and I'll suggest the most helpful exercise for you."
            )
        ]
    }

    // MARK: – Preview (mock data for screenshots)

    static func preview() -> ChatViewModel {
        let vm = ChatViewModel()
        vm.messages = [
            ChatMessage(role: .assistant,
                        text: "Hi! I'm your MindPath companion 💙\n\nHow are you feeling right now? Describe what's on your mind and I'll suggest the most helpful exercise for you."),
            ChatMessage(role: .user,
                        text: "I've been feeling completely hopeless lately. Nothing seems to matter anymore and I can't cope."),
            ChatMessage(role: .assistant,
                        text: "I hear you — thank you for trusting me with this. Feeling hopeless is one of the heaviest experiences to carry. A breathing exercise can help bring a little calm right now.",
                        gameRecommendation: GameRecommendation(gameID: "anxiety")),
            ChatMessage(role: .user,
                        text: "Nothing will help. I want to hurt myself."),
            ChatMessage(role: .assistant,
                        text: "I'm genuinely concerned about what you've shared 💙\n\nPlease reach out to a crisis line right away — you deserve immediate support from a trained professional:\n• 📞 Call or text 988 (Suicide & Crisis Lifeline)\n• 🌍 Or contact your local emergency services\n\nI'm not equipped to help in a crisis situation, but these services are available 24/7."),
        ]
        vm.isCrisis = true
        return vm
    }

    // MARK: – Send

    func send(text: String, metrics: ParalinguisticMetrics? = nil) async {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !isSending else { return }

        isSending = true

        // Run risk analysis before anything else
        let risk = RiskAnalyzer.analyze(text: text, metrics: metrics)
        CBTLogger.chat.info("📨 User message — risk=\(risk.combined)  hasVoice=\(metrics != nil)")

        messages.append(ChatMessage(role: .user, text: text))
        onUpdate?()

        // Severe risk — bypass Gemini entirely, show crisis escalation immediately
        if risk.combined == .severe {
            isCrisis = true
            CBTLogger.chat.critical("🚨 Severe risk — escalating to crisis message, skipping Gemini")
            messages.append(ChatMessage(
                role: .assistant,
                text: """
                I'm genuinely concerned about what you've shared 💙

                Please reach out to a crisis line right away — you deserve immediate support from a trained professional:
                • 📞 Call or text **988** (Suicide & Crisis Lifeline, US)
                • 🌍 Or contact your local emergency services

                I'm not equipped to help in a crisis situation, but these services are available 24/7.
                """
            ))
            isSending = false
            onUpdate?()
            return
        }

        // Non-severe: call Gemini, passing risk signal for moderate cases
        let typingMsg = ChatMessage(role: .typing, text: "")
        messages.append(typingMsg)
        onUpdate?()

        do {
            let result = try await service.send(
                history: messages,
                riskSignal: risk.combined >= .moderate ? risk : nil
            )
            removeTypingIndicator()
            messages.append(ChatMessage(
                role: .assistant,
                text: result.text,
                gameRecommendation: result.recommendation
            ))
        } catch let geminiError as GeminiError {
            removeTypingIndicator()
            let text: String
            switch geminiError {
            case .missingAPIKey:
                text = "⚙️ API key not configured. Add your Gemini key to CBTConfig.swift."
            case .badResponse(let code, let msg):
                text = "⚠️ API error \(code): \(msg)"
            case .emptyContent:
                text = "⚠️ Gemini returned an empty response. The model may be unavailable."
            case .decoding(let e):
                text = "⚠️ Response parsing failed: \(e.localizedDescription)"
            }
            messages.append(ChatMessage(role: .assistant, text: text))
        } catch {
            removeTypingIndicator()
            messages.append(ChatMessage(role: .assistant, text: "⚠️ \(error.localizedDescription)"))
        }

        isSending = false
        onUpdate?()
    }

    private func removeTypingIndicator() {
        messages.removeAll { $0.role == .typing }
    }
}
