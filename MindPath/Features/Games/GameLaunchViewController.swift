import UIKit

/// Full-screen overlay shown while Unity initialises, then hosting the stub game UI.
/// In production replace the stub section with UnityFramework's rootView presentation.
final class GameLaunchViewController: UIViewController {

    // Set by GamesCoordinator — mirror of NativeCallsProtocol callbacks.
    var onComplete: ((Int32) -> Void)?
    var onAbort:    (() -> Void)?

    private let gameName: String

    // Loading state
    private let spinner      = UIActivityIndicatorView(style: .large)
    private let loadingLabel = UILabel()

    // Stub game state (replaced by UnityFramework rootView in production)
    private let readyStack  = UIStackView()
    private let scoreLabel  = UILabel()
    private let scoreSlider = UISlider()

    init(gameName: String) {
        self.gameName = gameName
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        buildLoadingUI()
        buildReadyUI()
    }

    // MARK: – Loading UI

    private func buildLoadingUI() {
        spinner.color = .white
        spinner.startAnimating()
        spinner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(spinner)

        loadingLabel.text          = "Loading \(gameName)…"
        loadingLabel.font          = CBTFont.headline
        loadingLabel.textColor     = .white
        loadingLabel.textAlignment = .center
        loadingLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(loadingLabel)

        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -24),
            loadingLabel.topAnchor.constraint(equalTo: spinner.bottomAnchor, constant: CBTSpacing.base),
            loadingLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    // MARK: – Stub game UI

    private func buildReadyUI() {
        let titleLabel = UILabel.make(style: CBTFont.title, color: .white, alignment: .center)
        titleLabel.text = "🎮  \(gameName)"

        let noteLabel = UILabel.make(style: CBTFont.caption,
                                     color: UIColor.white.withAlphaComponent(0.5),
                                     alignment: .center)
        noteLabel.text = "Unity scene active"
        noteLabel.numberOfLines = 2

        scoreLabel.font          = CBTFont.bodyMedium
        scoreLabel.textColor     = UIColor.white.withAlphaComponent(0.8)
        scoreLabel.textAlignment = .center
        scoreLabel.text          = "Score: 75"

        scoreSlider.minimumValue = 0
        scoreSlider.maximumValue = 100
        scoreSlider.value        = 75
        scoreSlider.tintColor    = CBTColor.accent
        scoreSlider.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)

        let completeBtn = CBTButton(title: "Complete Session",    style: .primary)
        let abortBtn    = CBTButton(title: "Exit Without Saving", style: .ghost)
        completeBtn.addTarget(self, action: #selector(didTapComplete), for: .touchUpInside)
        abortBtn.addTarget(self,    action: #selector(didTapAbort),    for: .touchUpInside)

        readyStack.axis      = .vertical
        readyStack.spacing   = CBTSpacing.lg
        readyStack.alignment = .center
        readyStack.alpha     = 0
        readyStack.translatesAutoresizingMaskIntoConstraints = false
        [titleLabel, noteLabel, scoreLabel, scoreSlider, completeBtn, abortBtn]
            .forEach { readyStack.addArrangedSubview($0) }
        view.addSubview(readyStack)

        NSLayoutConstraint.activate([
            readyStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            readyStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            readyStack.leadingAnchor.constraint(equalTo: view.leadingAnchor,  constant: CBTSpacing.xl),
            readyStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),
            scoreSlider.widthAnchor.constraint(equalTo: readyStack.widthAnchor),
            completeBtn.widthAnchor.constraint(equalTo: readyStack.widthAnchor),
            abortBtn.widthAnchor.constraint(equalTo: readyStack.widthAnchor),
        ])
    }

    // MARK: – Transition (called by GamesCoordinator after Unity initialises)

    func transitionToReady() {
        spinner.stopAnimating()
        UIView.animate(withDuration: 0.25) { self.loadingLabel.alpha = 0 } completion: { _ in
            self.loadingLabel.isHidden = true
            UIView.animate(withDuration: 0.3) { self.readyStack.alpha = 1 }
        }
    }

    // MARK: – Actions

    @objc private func sliderChanged() {
        scoreLabel.text = "Score: \(Int(scoreSlider.value))"
    }

    @objc private func didTapComplete() {
        onComplete?(Int32(scoreSlider.value))
    }

    @objc private func didTapAbort() {
        onAbort?()
    }
}
