import Foundation

// MARK: – Errors

enum GeminiError: LocalizedError {
    case missingAPIKey
    case badResponse(Int, String)
    case emptyContent
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:          return "Gemini API key is not configured."
        case .badResponse(let c, let msg): return "API error \(c): \(msg)"
        case .emptyContent:           return "No response content from Gemini."
        case .decoding(let e):        return "Parsing error: \(e.localizedDescription)"
        }
    }
}

// MARK: – GeminiService

final class GeminiService {

    // MARK: – System prompt

    private let systemPrompt = """
    You are MindPath, a compassionate AI mental health companion that helps users practice \
    Cognitive Behavioral Therapy (CBT) techniques.

    BOUNDARIES — follow strictly:
    • Provide ONLY psychoeducation, coping guidance, and motivational support.
    • You are NOT a therapist. Never diagnose, prescribe, or claim clinical authority.
    • Always recommend a qualified mental health professional for ongoing care.

    AVAILABLE CBT MINI-GAMES:
    • adhd 🎯 — Attention-regulation tasks. Use for: difficulty concentrating, racing thoughts, scattered mind.
    • panic_attack 🌊 — 5-4-3-2-1 grounding exercises. Use for: panic, acute anxiety, feeling overwhelmed.
    • anxiety 🫁 — 4-7-8 guided breathing. Use for: general anxiety, stress, restlessness.

    RESPONSE FORMAT — always use this exact structure:
    1. One warm, empathetic sentence acknowledging what the user shared.
    2. One concise CBT insight or coping tip (2-3 sentences).
    3. On a new line, recommend the single best-matching game: [GAME:game_id]
       e.g.  [GAME:breathing_room]

    SAFETY OVERRIDE — if the user expresses suicidal ideation, self-harm intent, or acute crisis:
    Stop all coaching. Respond ONLY with:
    "I'm genuinely concerned about what you've shared. Please reach out to a crisis line \
    (call or text 988 in the US, or your local emergency number) right away — you deserve \
    immediate support from a trained professional."
    Do NOT include a [GAME:…] tag in this case.
    """

    // MARK: – Public

    func send(history: [ChatMessage], riskSignal: RiskSignal? = nil) async throws -> (text: String, recommendation: GameRecommendation?) {
        guard !CBTConfig.geminiAPIKey.isEmpty,
              !CBTConfig.geminiAPIKey.hasPrefix("YOUR_") else {
            throw GeminiError.missingAPIKey
        }

        let url = URL(string: "\(CBTConfig.geminiBaseURL)/\(CBTConfig.geminiModel):generateContent?key=\(CBTConfig.geminiAPIKey)")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try buildBody(history: history, riskSignal: riskSignal)

        let (data, response) = try await URLSession.shared.data(for: request)

        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            // Try to pull the server's error message for better diagnostics
            let serverMsg = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])
                .flatMap { $0["error"] as? [String: Any] }
                .flatMap { $0["message"] as? String } ?? "Unknown error"
            throw GeminiError.badResponse(http.statusCode, serverMsg)
        }

        return try parseResponse(data: data)
    }

    // MARK: – Request body

    private func buildBody(history: [ChatMessage], riskSignal: RiskSignal?) throws -> Data {
        // Gemini requires the first content to be role "user".
        // Drop any leading assistant messages (e.g. the app's welcome message).
        var contents: [[String: Any]] = []
        var seenUser = false
        for msg in history where msg.role != .typing {
            if msg.role == .user { seenUser = true }
            guard seenUser else { continue }
            let role = msg.role == .user ? "user" : "model"
            contents.append(["role": role, "parts": [["text": msg.text]]])
        }

        // For moderate risk, append a clinical context note so Gemini adjusts its tone
        var effectivePrompt = systemPrompt
        if let signal = riskSignal, signal.combined >= .moderate {
            let notes = signal.notes.joined(separator: "; ")
            effectivePrompt += """


            ⚠️ CLIENT RISK CONTEXT (non-diagnostic, for tone calibration only):
            The client's message triggered elevated distress indicators: \(notes).
            Respond with extra warmth and explicitly recommend professional support alongside any game recommendation.
            """
        }

        let body: [String: Any] = [
            "system_instruction": ["parts": [["text": effectivePrompt]]],
            "contents": contents,
            "generationConfig": [
                "temperature": 0.75,
                "maxOutputTokens": 600,
                "topP": 0.85
            ],
            "safetySettings": [
                ["category": "HARM_CATEGORY_HARASSMENT",        "threshold": "BLOCK_MEDIUM_AND_ABOVE"],
                ["category": "HARM_CATEGORY_HATE_SPEECH",       "threshold": "BLOCK_MEDIUM_AND_ABOVE"],
                ["category": "HARM_CATEGORY_SEXUALLY_EXPLICIT", "threshold": "BLOCK_MEDIUM_AND_ABOVE"],
                ["category": "HARM_CATEGORY_DANGEROUS_CONTENT", "threshold": "BLOCK_LOW_AND_ABOVE"]
            ]
        ]
        return try JSONSerialization.data(withJSONObject: body)
    }

    // MARK: – Response parsing

    private static let safetyFallback =
        "I'm not able to respond to that topic. If you're going through a difficult time, " +
        "please reach out to a qualified mental health professional or a crisis line such as 988."

    private func parseResponse(data: Data) throws -> (text: String, recommendation: GameRecommendation?) {
        guard
            let json       = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let candidates = json["candidates"] as? [[String: Any]],
            let first      = candidates.first
        else {
            throw GeminiError.emptyContent
        }

        // Gemini sets finishReason = "SAFETY" when its content filters block the response.
        // In that case content/parts may be absent — return a safe redirect instead of an error.
        if let reason = first["finishReason"] as? String, reason == "SAFETY" {
//            CBTLogger.chat.warning("⚠️ Gemini blocked response (finishReason=SAFETY) — showing safety fallback")
            return (Self.safetyFallback, nil)
        }

        guard
            let content = first["content"] as? [String: Any],
            let parts   = content["parts"] as? [[String: Any]],
            let raw     = parts.first?["text"] as? String
        else {
            throw GeminiError.emptyContent
        }

        return extractGameTag(from: raw)
    }

    // MARK: – Game tag extraction

    // Parses "[GAME:game_id]" from the end of the model response.
    private func extractGameTag(from raw: String) -> (text: String, recommendation: GameRecommendation?) {
        let pattern = #"\[GAME:([a-z_]+)\]"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
            return (raw.trimmingCharacters(in: .whitespacesAndNewlines), nil)
        }

        let range  = NSRange(raw.startIndex..., in: raw)
        var gameID: String? = nil

        if let match = regex.firstMatch(in: raw, range: range),
           let tagRange = Range(match.range(at: 1), in: raw) {
            gameID = String(raw[tagRange])
        }

        let cleanText = regex.stringByReplacingMatches(in: raw, range: range, withTemplate: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let recommendation = gameID.map { GameRecommendation(gameID: $0) }
        return (cleanText, recommendation)
    }
}
