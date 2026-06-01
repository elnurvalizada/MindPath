import UIKit

/// Bottom-sheet that handles a full voice-input session.
/// Starts recording on appear, ends only when the user taps "Send" or "Cancel".
final class SpeechRecordingViewController: UIViewController {

    // MARK: – Callback

    /// Called when the user taps Send. Passes final transcript + optional paralinguistic metrics.
    var onSend: ((String, ParalinguisticMetrics?) -> Void)?

    // MARK: – Services

    private let recognizer = SpeechRecognizer()

    // MARK: – State

    private var finalText:    String = ""
    private var lastMetrics:  ParalinguisticMetrics?
    private var isListening:  Bool   = false

    // MARK: – Subviews

    private let cancelButton   = UIButton(type: .system)
    private let titleLabel     = UILabel()
    private let waveformView   = WaveformView()
    private let transcriptView = UITextView()
    private let hintLabel      = UILabel()
    private let sendButton     = UIButton(type: .system)

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        buildUI()
        configureRecognizer()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startSession()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        recognizer.stop()
        waveformView.stopAnimating()
    }

    // MARK: – UI

    private func buildUI() {
        view.backgroundColor    = CBTColor.surface
        view.layer.cornerRadius = CBTRadius.xl
        view.clipsToBounds       = true


        // Cancel ✕ button — top-right
        let xImg = UIImage(systemName: "xmark.circle.fill",
                           withConfiguration: UIImage.SymbolConfiguration(pointSize: 26, weight: .regular))
        cancelButton.setImage(xImg, for: .normal)
        cancelButton.tintColor = CBTColor.textTertiary
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.addTarget(self, action: #selector(didTapCancel), for: .touchUpInside)
        view.addSubview(cancelButton)

        // "Listening…" title
        titleLabel.text      = "Listening…"
        titleLabel.font      = CBTFont.title
        titleLabel.textColor = CBTColor.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        // Waveform
        waveformView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(waveformView)

        // Live transcript text view
        transcriptView.isEditable        = false
        transcriptView.isScrollEnabled   = true
        transcriptView.font              = CBTFont.body
        transcriptView.textColor         = CBTColor.textPrimary
        transcriptView.backgroundColor   = CBTColor.surfaceElevated
        transcriptView.layer.cornerRadius = CBTRadius.md
        transcriptView.textContainerInset = UIEdgeInsets(
            top: CBTSpacing.md, left: CBTSpacing.md,
            bottom: CBTSpacing.md, right: CBTSpacing.md)
        transcriptView.text              = ""
        transcriptView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(transcriptView)

        // Placeholder inside transcript view
        let placeholder = UILabel()
        placeholder.text      = "Speak now…"
        placeholder.font      = CBTFont.body
        placeholder.textColor = CBTColor.textTertiary
        placeholder.translatesAutoresizingMaskIntoConstraints = false
        placeholder.tag       = 99
        transcriptView.addSubview(placeholder)

        // Hint label
        hintLabel.text      = "Tap Stop & Send when you're done"
        hintLabel.font      = CBTFont.caption
        hintLabel.textColor = CBTColor.textSecondary
        hintLabel.textAlignment = .center
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hintLabel)

        // Stop & Send button
        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.addTarget(self, action: #selector(didTapSend), for: .touchUpInside)
        sendButton.isEnabled = false
        configureSendButton(hasText: false)
        view.addSubview(sendButton)

        NSLayoutConstraint.activate([
            // Cancel
            cancelButton.topAnchor.constraint(equalTo: view.topAnchor, constant: CBTSpacing.md),
            cancelButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.base),

            // Title
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: CBTSpacing.lg),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            // Waveform
            waveformView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: CBTSpacing.xl),
            waveformView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            waveformView.heightAnchor.constraint(equalToConstant: 80),
            waveformView.widthAnchor.constraint(equalToConstant: 120),

            // Transcript
            transcriptView.topAnchor.constraint(equalTo: waveformView.bottomAnchor, constant: CBTSpacing.xl),
            transcriptView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            transcriptView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),
            transcriptView.heightAnchor.constraint(equalToConstant: 110),

            // Hint
            hintLabel.topAnchor.constraint(equalTo: transcriptView.bottomAnchor, constant: CBTSpacing.lg),
            hintLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            // Send button
            sendButton.topAnchor.constraint(equalTo: hintLabel.bottomAnchor, constant: CBTSpacing.xl),
            sendButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            sendButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            sendButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),
            sendButton.heightAnchor.constraint(equalToConstant: 56),
            sendButton.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor,
                                               constant: -CBTSpacing.xl),

            // Placeholder inside transcript view
            placeholder.topAnchor.constraint(equalTo: transcriptView.topAnchor, constant: CBTSpacing.md + 4),
            placeholder.leadingAnchor.constraint(equalTo: transcriptView.leadingAnchor, constant: CBTSpacing.md + 4)
        ])
    }

    private func configureSendButton(hasText: Bool) {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = hasText ? CBTColor.primary : CBTColor.textTertiary.withAlphaComponent(0.3)
        config.baseForegroundColor = hasText ? .white : CBTColor.textTertiary
        config.image = UIImage(systemName: hasText ? "paperplane.fill" : "mic.slash",
                               withConfiguration: UIImage.SymbolConfiguration(pointSize: 16))
        config.imagePlacement  = .leading
        config.imagePadding    = CBTSpacing.sm
        config.title           = hasText ? "Stop & Send" : "Waiting for speech…"
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var a = attrs; a.font = CBTFont.headline; return a
        }
        config.cornerStyle     = .large
        sendButton.configuration = config
    }

    // MARK: – Recording session

    private func configureRecognizer() {
        recognizer.delegate        = self
        recognizer.autoStopOnSilence = false
        recognizer.onAudioLevel    = { [weak self] level in
            self?.waveformView.audioLevel = level
        }
    }

    private func startSession() {
        waveformView.startAnimating()
        setListeningState(true)
        recognizer.start()
    }

    private func setListeningState(_ listening: Bool) {
        isListening = listening
        UIView.animate(withDuration: 0.25) {
            self.titleLabel.text      = listening ? "Listening…" : "Processing…"
            self.titleLabel.textColor = listening ? CBTColor.primary : CBTColor.textSecondary
        }
    }

    // MARK: – Actions

    @objc private func didTapSend() {
        let text = finalText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        recognizer.stop()
        dismiss(animated: true) { [weak self] in
            guard let self else { return }
            self.onSend?(text, self.lastMetrics)
        }
    }

    @objc private func didTapCancel() {
        recognizer.stop()
        dismiss(animated: true)
    }
}

// MARK: – SpeechRecognizerDelegate

extension SpeechRecordingViewController: SpeechRecognizerDelegate {

    func speechRecognizerDidStart(_ recognizer: SpeechRecognizer) {
        setListeningState(true)
    }

    func speechRecognizer(_ recognizer: SpeechRecognizer,
                          didRecognize text: String,
                          isFinal: Bool) {
        finalText = text
        transcriptView.text = text

        // Hide placeholder
        transcriptView.viewWithTag(99)?.isHidden = !text.isEmpty

        // Scroll to bottom of transcript
        let range = NSRange(location: transcriptView.text.count - 1, length: 0)
        transcriptView.scrollRangeToVisible(range)

        // Enable send once we have text
        let hasText = !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        sendButton.isEnabled = hasText
        configureSendButton(hasText: hasText)
    }

    func speechRecognizerDidStop(_ recognizer: SpeechRecognizer,
                                 metrics: ParalinguisticMetrics?) {
        lastMetrics = metrics
        setListeningState(false)
        waveformView.stopAnimating()

        // If user manually stopped but we still have text, re-enable send
        let hasText = !finalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        sendButton.isEnabled = hasText
        configureSendButton(hasText: hasText)
    }

    func speechRecognizer(_ recognizer: SpeechRecognizer, didFailWith error: Error) {
        titleLabel.text      = "Couldn't hear you"
        titleLabel.textColor = CBTColor.danger
        hintLabel.text       = error.localizedDescription
        waveformView.stopAnimating()
    }
}
