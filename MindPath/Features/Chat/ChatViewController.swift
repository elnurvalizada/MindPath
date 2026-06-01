import UIKit
import AVFoundation

final class ChatViewController: BaseViewController {

    // MARK: – Coordinator

    weak var coordinator: ChatCoordinator?

    // MARK: – State

    private let viewModel: ChatViewModel
    private let synthesizer = AVSpeechSynthesizer()
    private var lastSpokenIndex = -1

    init(viewModel: ChatViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    // MARK: – Subviews

    private let tableView    = UITableView()
    private let inputBar     = ChatInputBar()
    private let crisisBanner = CrisisBannerView()

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Chat"
        buildLayout()
        bindViewModel()
        tableView.reloadData()
    }

    // MARK: – Layout

    private func buildLayout() {
        // Crisis banner (hidden until isCrisis = true)
        crisisBanner.isHidden = true
        crisisBanner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(crisisBanner)

        // Table view
        tableView.backgroundColor      = .clear
        tableView.separatorStyle       = .none
        tableView.keyboardDismissMode  = .interactive
        tableView.alwaysBounceVertical = true
        tableView.rowHeight            = UITableView.automaticDimension
        tableView.estimatedRowHeight   = 72
        tableView.dataSource           = self
        tableView.allowsSelection      = false
        tableView.register(MessageBubbleCell.self,  forCellReuseIdentifier: MessageBubbleCell.reuseID)
        tableView.register(TypingIndicatorCell.self, forCellReuseIdentifier: TypingIndicatorCell.reuseID)
        tableView.contentInset         = UIEdgeInsets(top: CBTSpacing.sm, left: 0,
                                                      bottom: CBTSpacing.sm, right: 0)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        // Input bar
        inputBar.delegate = self
        inputBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(inputBar)

        NSLayoutConstraint.activate([
            crisisBanner.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            crisisBanner.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            crisisBanner.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            tableView.topAnchor.constraint(equalTo: crisisBanner.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: inputBar.topAnchor),

            inputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            inputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            inputBar.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor)
        ])
    }

    // MARK: – Binding

    private func bindViewModel() {
        viewModel.onUpdate = { [weak self] in
            guard let self else { return }
            self.tableView.reloadData()
            self.scrollToBottom(animated: true)

            if self.viewModel.isCrisis {
                self.crisisBanner.isHidden = false
            }

            if let last = self.viewModel.messages.last, last.role == .typing {
                let idx = IndexPath(row: self.viewModel.messages.count - 1, section: 0)
                if let cell = self.tableView.cellForRow(at: idx) as? TypingIndicatorCell {
                    cell.startAnimating()
                }
            }

            self.speakLatestAssistantMessage()
        }

        // Reflect state already set before binding (e.g. preview mode)
        if viewModel.isCrisis { crisisBanner.isHidden = false }
    }

    // MARK: – TTS

    private func speakLatestAssistantMessage() {
        let messages = viewModel.messages
        let lastIndex = messages.count - 1
        guard lastIndex > lastSpokenIndex,
              let last = messages.last,
              last.role == .assistant else { return }

        lastSpokenIndex = lastIndex

        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
        try? session.setActive(true)

        synthesizer.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(string: last.text)
        utterance.rate   = 0.5
        utterance.pitchMultiplier = 1.1
        utterance.volume = 0.9
        synthesizer.speak(utterance)
    }

    // MARK: – Scroll helpers

    private func scrollToBottom(animated: Bool) {
        let count = viewModel.messages.count
        guard count > 0 else { return }
        let idx = IndexPath(row: count - 1, section: 0)
        // Small delay lets autolayout size the new cell first
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            self.tableView.scrollToRow(at: idx, at: .bottom, animated: animated)
        }
    }
}

// MARK: – UITableViewDataSource

extension ChatViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.messages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let message = viewModel.messages[indexPath.row]

        if message.role == .typing {
            let cell = tableView.dequeueReusableCell(
                withIdentifier: TypingIndicatorCell.reuseID, for: indexPath) as! TypingIndicatorCell
            cell.startAnimating()
            return cell
        }

        let cell = tableView.dequeueReusableCell(
            withIdentifier: MessageBubbleCell.reuseID, for: indexPath) as! MessageBubbleCell

        cell.configure(with: message) { [weak self] gameID in
            self?.handleGameTap(gameID: gameID)
        }
        return cell
    }

    // MARK: – Game tap

    private func handleGameTap(gameID: String) {
        NotificationCenter.default.post(
            name: .launchGame,
            object: nil,
            userInfo: ["gameID": gameID]
        )
    }
}

// MARK: – ChatInputBarDelegate

extension ChatViewController: ChatInputBarDelegate {

    func inputBar(_ bar: ChatInputBar, didSend text: String, metrics: ParalinguisticMetrics?) {
        Task {
            await viewModel.send(text: text, metrics: metrics)
        }
    }
}
