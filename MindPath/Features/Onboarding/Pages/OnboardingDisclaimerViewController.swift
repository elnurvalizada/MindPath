import UIKit

final class OnboardingDisclaimerViewController: UIViewController {

    var onAgree: (() -> Void)?

    // MARK: – Subviews

    private let progressView  = OnboardingProgressView(steps: 4)
    private let scrollView    = UIScrollView()
    private let contentStack  = UIStackView()
    private let checkboxButton = UIButton(type: .system)
    private let agreeButton   = CBTButton(title: "I Understand & Agree", style: .primary)

    private var hasAgreed = false {
        didSet {
            agreeButton.isEnabled = hasAgreed
            agreeButton.alpha     = hasAgreed ? 1 : 0.4
            updateCheckbox()
        }
    }

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = CBTColor.background
        navigationItem.hidesBackButton = true
        buildUI()
        progressView.setStep(0)
    }

    // MARK: – UI

    private func buildUI() {
        // Progress
        progressView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(progressView)

        // Scroll
        scrollView.alwaysBounceVertical = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)

        contentStack.axis    = .vertical
        contentStack.spacing = CBTSpacing.xl
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        // Header
        let headerStack = UIStackView()
        headerStack.axis    = .vertical
        headerStack.spacing = CBTSpacing.sm
        headerStack.alignment = .center

        let icon = UILabel()
        icon.text = "⚠️"
        icon.font = UIFont.systemFont(ofSize: 48)
        icon.textAlignment = .center

        let title = UILabel.make(style: CBTFont.largeTitle, alignment: .center)
        title.text = "Before We Begin"

        let sub = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary, alignment: .center)
        sub.text = "Please read this carefully"

        headerStack.addArrangedSubview(icon)
        headerStack.addArrangedSubview(title)
        headerStack.addArrangedSubview(sub)
        contentStack.addArrangedSubview(headerStack)

        // Disclaimer cards
        contentStack.addArrangedSubview(makeClauseCard(
            icon: "🚫",
            title: "Not a therapy replacement",
            body: "MindPath is not a licensed therapist and does not provide clinical treatment, diagnosis, or medical advice."
        ))
        contentStack.addArrangedSubview(makeClauseCard(
            icon: "📚",
            title: "For education & coping only",
            body: "This app provides psychoeducation, CBT-based exercises, and motivational support to help you build healthy habits."
        ))
        contentStack.addArrangedSubview(makeClauseCard(
            icon: "🆘",
            title: "Crisis escalation",
            body: "If you are in immediate danger or experiencing a mental health crisis, the app will direct you to emergency services. Please call 988 or your local emergency number."
        ))
        contentStack.addArrangedSubview(makeClauseCard(
            icon: "🗑️",
            title: "Data retention",
            body: "Conversation data is automatically deleted after 7 days. Audio is never stored."
        ))

        // Checkbox row
        let checkRow = UIStackView()
        checkRow.axis    = .horizontal
        checkRow.spacing = CBTSpacing.md
        checkRow.alignment = .top

        checkboxButton.translatesAutoresizingMaskIntoConstraints = false
        checkboxButton.addTarget(self, action: #selector(didToggleCheckbox), for: .touchUpInside)
        updateCheckbox()
        checkboxButton.widthAnchor.constraint(equalToConstant: 28).isActive = true
        checkboxButton.heightAnchor.constraint(equalToConstant: 28).isActive = true

        let checkLabel = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary)
        checkLabel.text = "I understand that MindPath is not a substitute for professional mental health care."

        checkRow.addArrangedSubview(checkboxButton)
        checkRow.addArrangedSubview(checkLabel)
        contentStack.addArrangedSubview(checkRow)

        // Agree button
        agreeButton.isEnabled = false
        agreeButton.alpha     = 0.4
        agreeButton.addTarget(self, action: #selector(didTapAgree), for: .touchUpInside)
        contentStack.addArrangedSubview(agreeButton)

        NSLayoutConstraint.activate([
            progressView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: CBTSpacing.base),
            progressView.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            scrollView.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: CBTSpacing.base),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: CBTSpacing.xl),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: CBTSpacing.xl),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -CBTSpacing.xl),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -CBTSpacing.xl),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -CBTSpacing.xl * 2)
        ])
    }

    private func makeClauseCard(icon: String, title: String, body: String) -> UIView {
        let card = CBTCard()

        let row = UIStackView()
        row.axis    = .horizontal
        row.spacing = CBTSpacing.md
        row.alignment = .top

        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = UIFont.systemFont(ofSize: 22)
        iconLabel.widthAnchor.constraint(equalToConstant: 30).isActive = true

        let textStack = UIStackView()
        textStack.axis    = .vertical
        textStack.spacing = CBTSpacing.xs

        let t = UILabel.make(style: CBTFont.headline)
        t.text = title
        let b = UILabel.make(style: CBTFont.subhead, color: CBTColor.textSecondary)
        b.text = body

        textStack.addArrangedSubview(t)
        textStack.addArrangedSubview(b)
        row.addArrangedSubview(iconLabel)
        row.addArrangedSubview(textStack)
        card.add(row)
        return card
    }

    private func updateCheckbox() {
        let name = hasAgreed ? "checkmark.square.fill" : "square"
        let img  = UIImage(systemName: name,
                           withConfiguration: UIImage.SymbolConfiguration(pointSize: 24))
        checkboxButton.setImage(img, for: .normal)
        checkboxButton.tintColor = hasAgreed ? CBTColor.primary : CBTColor.textTertiary
    }

    // MARK: – Actions

    @objc private func didToggleCheckbox() {
        hasAgreed.toggle()
    }

    @objc private func didTapAgree() {
        onAgree?()
    }
}

