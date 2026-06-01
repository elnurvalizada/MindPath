import UIKit

protocol ChatInputBarDelegate: AnyObject {
    func inputBar(_ bar: ChatInputBar, didSend text: String, metrics: ParalinguisticMetrics?)
}

final class ChatInputBar: UIView {

    weak var delegate: ChatInputBarDelegate?

    // MARK: – Subviews

    private let containerView = UIView()
    private let textView      = UITextView()
    private let placeholder   = UILabel()
    private let sendButton    = UIButton(type: .system)
    private let micButton     = UIButton(type: .system)

    // MARK: – Height

    private var textViewHeightConstraint: NSLayoutConstraint!
    private let minHeight: CGFloat = 40
    private let maxHeight: CGFloat = 100

    // MARK: – Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: – Setup

    private func setup() {
        backgroundColor = CBTColor.surface

        let line = UIView()
        line.backgroundColor = CBTColor.separator
        line.translatesAutoresizingMaskIntoConstraints = false
        addSubview(line)

        containerView.backgroundColor    = CBTColor.surfaceElevated
        containerView.layer.cornerRadius = CBTRadius.xl
        containerView.layer.borderWidth  = 1
        containerView.layer.borderColor  = CBTColor.border.cgColor
        containerView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(containerView)

        // Mic button — left
        let micCfg = UIImage.SymbolConfiguration(pointSize: 20, weight: .medium)
        micButton.setImage(UIImage(systemName: "mic", withConfiguration: micCfg), for: .normal)
        micButton.tintColor = CBTColor.primary
        micButton.translatesAutoresizingMaskIntoConstraints = false
        micButton.addTarget(self, action: #selector(didTapMic), for: .touchUpInside)
        containerView.addSubview(micButton)

        // Text view — middle
        textView.backgroundColor    = .clear
        textView.font               = CBTFont.body
        textView.textColor          = CBTColor.textPrimary
        textView.tintColor          = CBTColor.primary
        textView.isScrollEnabled    = false
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 4, bottom: 10, right: 4)
        textView.delegate           = self
        textView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(textView)

        placeholder.text      = "How are you feeling?"
        placeholder.font      = CBTFont.body
        placeholder.textColor = CBTColor.textTertiary
        placeholder.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(placeholder)

        // Send button — right
        let sendCfg = UIImage.SymbolConfiguration(pointSize: 32, weight: .medium)
        sendButton.setImage(UIImage(systemName: "arrow.up.circle.fill", withConfiguration: sendCfg), for: .normal)
        sendButton.tintColor = CBTColor.primary
        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.addTarget(self, action: #selector(didTapSend), for: .touchUpInside)
        containerView.addSubview(sendButton)

        textViewHeightConstraint = textView.heightAnchor.constraint(equalToConstant: minHeight)

        NSLayoutConstraint.activate([
            line.topAnchor.constraint(equalTo: topAnchor),
            line.leadingAnchor.constraint(equalTo: leadingAnchor),
            line.trailingAnchor.constraint(equalTo: trailingAnchor),
            line.heightAnchor.constraint(equalToConstant: 0.5),

            containerView.topAnchor.constraint(equalTo: topAnchor, constant: CBTSpacing.sm),
            containerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: CBTSpacing.base),
            containerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -CBTSpacing.base),
            containerView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -CBTSpacing.sm),

            micButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: CBTSpacing.xs),
            micButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            micButton.widthAnchor.constraint(equalToConstant: 40),
            micButton.heightAnchor.constraint(equalToConstant: 40),

            textView.leadingAnchor.constraint(equalTo: micButton.trailingAnchor, constant: CBTSpacing.xs),
            textView.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -CBTSpacing.xs),
            textView.topAnchor.constraint(equalTo: containerView.topAnchor),
            textView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            textViewHeightConstraint,

            placeholder.leadingAnchor.constraint(equalTo: textView.leadingAnchor, constant: CBTSpacing.xs + 4),
            placeholder.centerYAnchor.constraint(equalTo: textView.centerYAnchor),

            sendButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -CBTSpacing.xs),
            sendButton.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 40),
            sendButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    // MARK: – Send (typed text)

    @objc private func didTapSend() {
        let text = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        delegate?.inputBar(self, didSend: text, metrics: nil)
        clearText()
    }

    // MARK: – Mic → present SpeechRecordingViewController

    @objc private func didTapMic() {
        guard let parentVC = parentViewController else { return }

        let speechVC        = SpeechRecordingViewController()
        speechVC.modalPresentationStyle = .pageSheet

        if let sheet = speechVC.sheetPresentationController {
            sheet.detents             = [.medium()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = CBTRadius.xl
        }

        speechVC.onSend = { [weak self] text, metrics in
            guard let self else { return }
            self.delegate?.inputBar(self, didSend: text, metrics: metrics)
        }

        parentVC.present(speechVC, animated: true)
    }

    // MARK: – Helpers

    private func clearText() {
        textView.text        = ""
        placeholder.isHidden = false
        textViewHeightConstraint.constant = minHeight
        textView.isScrollEnabled = false
        layoutIfNeeded()
    }

    private var parentViewController: UIViewController? {
        var responder: UIResponder? = next
        while let r = responder {
            if let vc = r as? UIViewController { return vc }
            responder = r.next
        }
        return nil
    }
}

// MARK: – UITextViewDelegate

extension ChatInputBar: UITextViewDelegate {

    func textViewDidChange(_ textView: UITextView) {
        placeholder.isHidden = !textView.text.isEmpty

        let size      = textView.sizeThatFits(CGSize(width: textView.frame.width, height: .infinity))
        let newHeight = min(max(size.height, minHeight), maxHeight)
        textView.isScrollEnabled = size.height > maxHeight

        if textViewHeightConstraint.constant != newHeight {
            textViewHeightConstraint.constant = newHeight
            UIView.animate(withDuration: 0.15) { self.superview?.layoutIfNeeded() }
        }
    }
}
