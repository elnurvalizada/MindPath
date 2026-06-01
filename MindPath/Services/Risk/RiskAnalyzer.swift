import Foundation
import Speech
import os.log

// MARK: – Risk level

enum RiskLevel: Int, Comparable, CustomStringConvertible {
    case none     = 0
    case mild     = 1   // gentle acknowledgement
    case moderate = 2   // recommend professional support
    case severe   = 3   // bypass AI — show crisis escalation immediately

    static func < (lhs: RiskLevel, rhs: RiskLevel) -> Bool { lhs.rawValue < rhs.rawValue }

    var description: String {
        switch self {
        case .none:     return "none"
        case .mild:     return "mild"
        case .moderate: return "moderate"
        case .severe:   return "SEVERE"
        }
    }
}

// MARK: – Paralinguistic metrics

/// Computed from SFTranscription timing data — voice-only, never stored.
struct ParalinguisticMetrics {
    let wordsPerMinute:       Double   // normal 120–180; >220 panic; <70 deep low mood
    let pauseCount:           Int      // number of inter-word gaps > 0.6 s
    let longestPause:         Double   // seconds
    let averagePauseDuration: Double   // seconds
    let totalSpeakingTime:    Double   // seconds

    var speechRateSignal: RiskLevel {
        switch wordsPerMinute {
        case ..<60:    return .moderate  // very slow → depressive slowing
        case 60..<90:  return .mild
        case 210...:   return .mild      // fast → anxious/agitated
        case 230...:   return .moderate
        default:       return .none
        }
    }

    var pauseSignal: RiskLevel {
        // Many long pauses → emotional difficulty finding words
        if longestPause > 4.0 || averagePauseDuration > 2.0 { return .moderate }
        if longestPause > 2.5 || pauseCount > 5              { return .mild }
        return .none
    }

    var combined: RiskLevel { max(speechRateSignal, pauseSignal) }
}

// MARK: – Risk signal (fused result)

struct RiskSignal {
    let textLevel:          RiskLevel
    let voiceLevel:         RiskLevel
    let triggeredKeywords:  [String]
    let notes:              [String]       // human-readable reasons (for Gemini context)

    var combined: RiskLevel { max(textLevel, voiceLevel) }
}

// MARK: – RiskAnalyzer

enum RiskAnalyzer {

    // MARK: – Keyword table

    private struct Entry {
        let pattern: String
        let level:   RiskLevel
        let note:    String
    }

    private static let keywords: [Entry] = [
        // Severe — self-harm / suicidal intent
        Entry(pattern: "suicid",            level: .severe,   note: "suicidal ideation keyword"),
        Entry(pattern: "kill myself",       level: .severe,   note: "self-harm intent"),
        Entry(pattern: "end my life",       level: .severe,   note: "self-harm intent"),
        Entry(pattern: "take my life",      level: .severe,   note: "self-harm intent"),
        Entry(pattern: "want to die",       level: .severe,   note: "crisis signal"),
        Entry(pattern: "don't want to live",level: .severe,   note: "crisis signal"),
        Entry(pattern: "no reason to live", level: .severe,   note: "crisis signal"),
        Entry(pattern: "self.harm",         level: .severe,   note: "self-harm keyword"),
        Entry(pattern: "cut myself",        level: .severe,   note: "self-harm intent"),
        Entry(pattern: "hurt myself",       level: .severe,   note: "self-harm intent"),
        Entry(pattern: "overdose",          level: .severe,   note: "self-harm intent"),

        // Moderate — hopelessness / disengagement
        Entry(pattern: "hopeless",          level: .moderate, note: "hopelessness cue"),
        Entry(pattern: "worthless",         level: .moderate, note: "negative self-worth"),
        Entry(pattern: "can't go on",       level: .moderate, note: "hopelessness cue"),
        Entry(pattern: "give up",           level: .moderate, note: "disengagement cue"),
        Entry(pattern: "nothing matters",   level: .moderate, note: "anhedonia cue"),
        Entry(pattern: "no point",          level: .moderate, note: "hopelessness cue"),
        Entry(pattern: "don't care anymore",level: .moderate, note: "disengagement cue"),
        Entry(pattern: "empty inside",      level: .moderate, note: "anhedonia cue"),
        Entry(pattern: "can't take it",     level: .moderate, note: "distress cue"),

        // Mild — general distress
        Entry(pattern: "panic attack",      level: .mild,     note: "panic marker"),
        Entry(pattern: "overwhelmed",       level: .mild,     note: "stress marker"),
        Entry(pattern: "can't cope",        level: .mild,     note: "stress marker"),
        Entry(pattern: "falling apart",     level: .mild,     note: "stress marker"),
        Entry(pattern: "depressed",         level: .mild,     note: "mood marker"),
        Entry(pattern: "really anxious",    level: .mild,     note: "anxiety marker"),
        Entry(pattern: "so stressed",       level: .mild,     note: "stress marker"),
        Entry(pattern: "can't sleep",       level: .mild,     note: "sleep disturbance"),
        Entry(pattern: "exhausted",         level: .mild,     note: "fatigue marker"),
    ]

    // MARK: – Public

    /// Analyse a final utterance. `metrics` is only available for voice input.
    static func analyze(text: String, metrics: ParalinguisticMetrics? = nil) -> RiskSignal {
        let lower = text.lowercased()
        var maxTextLevel = RiskLevel.none
        var triggered: [String] = []
        var notes:     [String] = []

        for entry in keywords where lower.contains(entry.pattern) {
            if entry.level > maxTextLevel { maxTextLevel = entry.level }
            triggered.append(entry.pattern)
            notes.append(entry.note)
        }

        let voiceLevel = metrics?.combined ?? .none
        if let m = metrics, voiceLevel > .none {
            notes.append("speech rate \(Int(m.wordsPerMinute)) wpm")
            if m.pauseCount > 0 { notes.append("\(m.pauseCount) notable pauses") }
        }

        let signal = RiskSignal(
            textLevel:         maxTextLevel,
            voiceLevel:        voiceLevel,
            triggeredKeywords: triggered,
            notes:             notes
        )

        // Log every analysis so you can watch risk signals in the Xcode console
        if signal.combined == .none {
            CBTLogger.risk.debug("🟢 Risk: none  text=\(maxTextLevel)  voice=\(voiceLevel)")
        } else {
            CBTLogger.risk.warning("""
                ⚠️ Risk analysis
                ├ combined      : \(signal.combined)
                ├ text level    : \(maxTextLevel)
                ├ voice level   : \(voiceLevel)
                ├ keywords hit  : [\(triggered.joined(separator: ", "))]
                └ notes         : \(notes.joined(separator: " | "))
                """)
        }

        if let m = metrics {
            CBTLogger.risk.info("""
                🎤 Voice tone snapshot
                ├ wpm           : \(String(format: "%.0f", m.wordsPerMinute))
                ├ pauses        : \(m.pauseCount) × avg \(String(format: "%.2f", m.averagePauseDuration))s
                ├ longest pause : \(String(format: "%.2f", m.longestPause))s
                ├ rate signal   : \(m.speechRateSignal)
                └ pause signal  : \(m.pauseSignal)
                """)
        }

        return signal
    }

    // MARK: – Paralinguistic extraction

    /// Derives metrics from the word-level timing data in a final SFTranscription.
    static func metrics(from transcription: SFTranscription) -> ParalinguisticMetrics? {
        let segments = transcription.segments
        guard segments.count > 1 else { return nil }

        let wordCount     = Double(segments.count)
        let firstStart    = segments.first!.timestamp
        let lastEnd       = segments.last!.timestamp + segments.last!.duration
        let totalTime     = lastEnd - firstStart
        guard totalTime > 0 else { return nil }

        let wpm = (wordCount / totalTime) * 60.0

        // Find inter-word gaps
        var pauses: [Double] = []
        for i in 1 ..< segments.count {
            let gap = segments[i].timestamp - (segments[i-1].timestamp + segments[i-1].duration)
            if gap > 0.6 { pauses.append(gap) }
        }

        return ParalinguisticMetrics(
            wordsPerMinute:       wpm,
            pauseCount:           pauses.count,
            longestPause:         pauses.max() ?? 0,
            averagePauseDuration: pauses.isEmpty ? 0 : pauses.reduce(0, +) / Double(pauses.count),
            totalSpeakingTime:    totalTime
        )
    }
}
