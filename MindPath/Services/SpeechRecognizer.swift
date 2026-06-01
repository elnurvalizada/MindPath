import Speech
import AVFoundation
import os.log

// MARK: – SpeechRecognizerDelegate

protocol SpeechRecognizerDelegate: AnyObject {
    /// Called once the audio engine is running and listening.
    func speechRecognizerDidStart(_ recognizer: SpeechRecognizer)
    /// Called continuously as new words are recognised (interim results).
    func speechRecognizer(_ recognizer: SpeechRecognizer, didRecognize text: String, isFinal: Bool)
    /// Called when recognition ends. `metrics` is non-nil for utterances with ≥2 words.
    func speechRecognizerDidStop(_ recognizer: SpeechRecognizer, metrics: ParalinguisticMetrics?)
    /// Called when a permission or hardware error occurs.
    func speechRecognizer(_ recognizer: SpeechRecognizer, didFailWith error: Error)
}

// MARK: – SpeechRecognizer

final class SpeechRecognizer: NSObject {

    // MARK: – State

    enum State { case idle, recording }
    private(set) var state: State = .idle

    weak var delegate: SpeechRecognizerDelegate?

    /// Called on the main thread with a normalised 0–1 RMS audio level every audio buffer.
    var onAudioLevel: ((Float) -> Void)?

    /// When true (default) the session ends automatically after 2 s of silence.
    /// Set to false when the UI provides an explicit stop button.
    var autoStopOnSilence: Bool = true

    // MARK: – Private

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale.current)
    private let audioEngine      = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask:    SFSpeechRecognitionTask?

    private var pendingMetrics: ParalinguisticMetrics?

    private var silenceTimer: Timer?
    private let silenceTimeout: TimeInterval = 2.0

    // MARK: – Permissions

    static func requestPermissions(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            guard authStatus == .authorized else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            AVAudioApplication.requestRecordPermission { granted in
                DispatchQueue.main.async { completion(granted) }
            }
        }
    }

    // MARK: – Start

    func start() {
        guard state == .idle else { return }

        SpeechRecognizer.requestPermissions { [weak self] granted in
            guard let self, granted else {
                self?.delegate?.speechRecognizer(
                    self ?? SpeechRecognizer(),
                    didFailWith: SpeechError.permissionDenied)
                return
            }
            do {
                try self.beginRecognition()
            } catch {
                self.delegate?.speechRecognizer(self, didFailWith: error)
            }
        }
    }

    // MARK: – Stop

    func stop() {
        guard state == .recording else { return }
        silenceTimer?.invalidate()
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionRequest = nil
        recognitionTask    = nil
        state              = .idle
        let metrics = pendingMetrics
        pendingMetrics = nil
        CBTLogger.speech.info("🎙️ Recording stopped — metrics available: \(metrics != nil)")
        DispatchQueue.main.async { self.delegate?.speechRecognizerDidStop(self, metrics: metrics) }
    }

    // MARK: – Private – Begin recognition

    private func beginRecognition() throws {
        // Tear down any previous session
        recognitionTask?.cancel()
        recognitionTask    = nil
        recognitionRequest = nil

        // Configure audio session for recording
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement, options: .duckOthers)
        try session.setActive(true, options: .notifyOthersOnDeactivation)

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults       = true
        request.requiresOnDeviceRecognition      = false
        recognitionRequest = request

        // Install audio tap — feed recognition AND compute RMS for the waveform
        let inputNode = audioEngine.inputNode
        let format    = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
            let level = Self.rmsLevel(from: buffer)
            DispatchQueue.main.async { self?.onAudioLevel?(level) }
        }

        audioEngine.prepare()
        try audioEngine.start()
        state = .recording

        CBTLogger.speech.info("🎙️ Recording started")

        // Notify delegate immediately so UI can update before any words are spoken
        DispatchQueue.main.async { self.delegate?.speechRecognizerDidStart(self) }

        // Start recognition task
        recognitionTask = speechRecognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }

            if let result {
                let text    = result.bestTranscription.formattedString
                let isFinal = result.isFinal

                // Always compute metrics from the latest transcription timing data
                if let m = RiskAnalyzer.metrics(from: result.bestTranscription) {
                    self.pendingMetrics = m

                    if isFinal {
                        CBTLogger.speech.info("""
                            🎙️ Final transcription
                            ├ text          : \"\(text, privacy: .private)\"
                            ├ duration      : \(String(format: "%.1f", m.totalSpeakingTime))s
                            ├ words/min     : \(String(format: "%.0f", m.wordsPerMinute)) wpm  [\(Self.wpmLabel(m.wordsPerMinute))]
                            ├ pauses (>0.6s): \(m.pauseCount)
                            ├ longest pause : \(String(format: "%.2f", m.longestPause))s
                            ├ avg pause     : \(String(format: "%.2f", m.averagePauseDuration))s
                            ├ rate signal   : \(m.speechRateSignal)
                            └ pause signal  : \(m.pauseSignal)
                            """)
                    } else {
                        CBTLogger.speech.debug("""
                            🎙️ Interim  wpm=\(String(format: "%.0f", m.wordsPerMinute)) \
                            pauses=\(m.pauseCount) \
                            text=\"\(text, privacy: .private)\"
                            """)
                    }
                }

                DispatchQueue.main.async {
                    self.delegate?.speechRecognizer(self, didRecognize: text, isFinal: isFinal)
                    self.resetSilenceTimer()
                }
                if isFinal { self.stop() }
                else if self.autoStopOnSilence { self.resetSilenceTimer() }
            }

            if let error {
                let nsErr = error as NSError
                // Code 1110 = no speech detected — treat as normal stop
                if nsErr.code != 1110 {
                    DispatchQueue.main.async {
                        self.delegate?.speechRecognizer(self, didFailWith: error)
                    }
                }
                self.stop()
            }
        }

        if autoStopOnSilence { resetSilenceTimer() }
    }

    // MARK: – Audio metering

    private static func rmsLevel(from buffer: AVAudioPCMBuffer) -> Float {
        guard let data = buffer.floatChannelData?.pointee else { return 0 }
        let count = Int(buffer.frameLength)
        guard count > 0 else { return 0 }
        var sum: Float = 0
        for i in 0..<count { sum += data[i] * data[i] }
        let rms = sqrt(sum / Float(count))
        // Typical speech RMS 0.01–0.15 → map to a visible 0–1 range
        return min(1.0, rms * 10.0)
    }

    // MARK: – Log helpers

    private static func wpmLabel(_ wpm: Double) -> String {
        switch wpm {
        case ..<60:   return "very slow"
        case 60..<90: return "slow"
        case 90..<120: return "below normal"
        case 120..<180: return "normal"
        case 180..<210: return "fast"
        case 210..<230: return "very fast"
        default:        return "rapid/agitated"
        }
    }

    // MARK: – Silence timer

    private func resetSilenceTimer() {
        silenceTimer?.invalidate()
        silenceTimer = Timer.scheduledTimer(withTimeInterval: silenceTimeout, repeats: false) { [weak self] _ in
            self?.stop()
        }
    }
}

// MARK: – Errors

enum SpeechError: LocalizedError {
    case permissionDenied
    var errorDescription: String? {
        "Microphone or speech recognition permission was denied. Enable it in Settings → MindPath."
    }
}
