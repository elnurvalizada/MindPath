import UIKit

// MARK: – Period model

private enum ChartPeriod: Int, CaseIterable {
    case today, yesterday, week, month

    var title: String {
        switch self {
        case .today:     return "Today"
        case .yesterday: return "Yesterday"
        case .week:      return "Week"
        case .month:     return "Month"
        }
    }

    var lineColor: UIColor {
        switch self {
        case .today:     return CBTColor.primary
        case .yesterday: return CBTColor.accent
        case .week:      return CBTColor.warning
        case .month:     return UIColor(hex: "#9B6FD8")
        }
    }

    var dataPoints: [ChartDataPoint] {
        switch self {
        case .today:
            return zip(
                ["6am","7","8","9","10","11","12pm","1","2","3","4","5","6","7","8","9pm"],
                [0.3, 0.35, 0.45, 0.5, 0.65, 0.7, 0.68, 0.72, 0.75, 0.7, 0.65, 0.8, 0.85, 0.78, 0.72, 0.68]
            ).map { ChartDataPoint(label: $0, value: $1) }

        case .yesterday:
            return zip(
                ["6am","8","10","12pm","2","4","6","8","10pm"],
                [0.4, 0.5, 0.45, 0.6, 0.55, 0.7, 0.65, 0.6, 0.5]
            ).map { ChartDataPoint(label: $0, value: $1) }

        case .week:
            return zip(
                ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"],
                [0.55, 0.6, 0.5, 0.7, 0.75, 0.85, 0.8]
            ).map { ChartDataPoint(label: $0, value: $1) }

        case .month:
            let labels = (1...30).map { d -> String in
                d % 5 == 1 ? "D\(d)" : ""
            }
            let values: [CGFloat] = [
                0.4, 0.45, 0.5, 0.48, 0.55, 0.6, 0.58, 0.62, 0.65, 0.63,
                0.7, 0.68, 0.72, 0.75, 0.73, 0.78, 0.76, 0.8, 0.78, 0.82,
                0.79, 0.83, 0.85, 0.84, 0.87, 0.85, 0.88, 0.86, 0.9, 0.88
            ]
            return zip(labels, values).map { ChartDataPoint(label: $0, value: $1) }
        }
    }
}

// MARK: – ProgressViewController

final class ProgressViewController: BaseViewController {

    weak var coordinator: ProgressCoordinator?

    // MARK: – Subviews

    private let scrollView   = UIScrollView()
    private let contentStack = UIStackView()

    // Chart card components
    private let chart         = LineChartView()
    private let periodControl = UISegmentedControl(
        items: ChartPeriod.allCases.map { $0.title }
    )
    private var currentPeriod: ChartPeriod = .today

    // History card inner stack — repopulated on each appearance
    private let historyRowsStack: UIStackView = {
        let s = UIStackView()
        s.axis    = .vertical
        s.spacing = CBTSpacing.md
        return s
    }()

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "My Progress"
        buildLayout()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleGameDone),
            name: .gameDone,
            object: nil
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshHistoryRows()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        loadChart(period: currentPeriod, animated: true)
    }

    @objc private func handleGameDone() {
        refreshHistoryRows()
    }

    // MARK: – Layout

    private func buildLayout() {
        scrollView.alwaysBounceVertical = true
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        contentStack.axis    = .vertical
        contentStack.spacing = CBTSpacing.xl
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: CBTSpacing.xl),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: CBTSpacing.base),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -CBTSpacing.base),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -CBTSpacing.xxxl),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -CBTSpacing.base * 2)
        ])

        contentStack.addArrangedSubview(buildChartCard())
        contentStack.addArrangedSubview(buildStreakCard())
        contentStack.addArrangedSubview(buildStatsRow())
        contentStack.addArrangedSubview(buildHistoryCard())
        contentStack.addArrangedSubview(buildMissionsCard())
        contentStack.addArrangedSubview(buildAchievementsCard())
    }

    // MARK: – Chart card

    private func buildChartCard() -> UIView {
        let card = CBTCard()

        // Header row
        let header = UIStackView()
        header.axis      = .horizontal
        header.alignment = .center

        let titleLbl = UILabel.make(style: CBTFont.headline)
        titleLbl.text = "Mood Trend"

        let metaLbl = UILabel.make(style: CBTFont.caption, color: CBTColor.textTertiary)
        metaLbl.text = "1 = low · 5 = excellent"

        header.addArrangedSubview(titleLbl)
        header.addArrangedSubview(UIView())     // spacer
        header.addArrangedSubview(metaLbl)

        // Period segmented control
        periodControl.selectedSegmentIndex = 0
        styleSegmentedControl()
        periodControl.addTarget(self, action: #selector(periodChanged), for: .valueChanged)

        // Chart
        chart.translatesAutoresizingMaskIntoConstraints = false
        chart.heightAnchor.constraint(equalToConstant: 200).isActive = true

        card.add(header, periodControl, chart)
        return card
    }

    private func styleSegmentedControl() {
        let normal: [NSAttributedString.Key: Any] = [
            .font: CBTFont.captionBold,
            .foregroundColor: CBTColor.textSecondary
        ]
        let selected: [NSAttributedString.Key: Any] = [
            .font: CBTFont.captionBold,
            .foregroundColor: CBTColor.primary
        ]
        periodControl.setTitleTextAttributes(normal, for: .normal)
        periodControl.setTitleTextAttributes(selected, for: .selected)
        periodControl.selectedSegmentTintColor = CBTColor.primary.withAlphaComponent(0.12)

        // Remove default background
        periodControl.backgroundColor = CBTColor.border.withAlphaComponent(0.3)
        periodControl.layer.cornerRadius = CBTRadius.md
        periodControl.clipsToBounds = true
    }

    private func loadChart(period: ChartPeriod, animated: Bool) {
        chart.updateLineColor(period.lineColor)
        chart.setData(period.dataPoints, animated: animated)
    }

    // MARK: – Period selector

    @objc private func periodChanged() {
        guard let period = ChartPeriod(rawValue: periodControl.selectedSegmentIndex) else { return }
        currentPeriod = period

        // Flip transition on the chart
        UIView.transition(with: chart, duration: 0.25, options: .transitionCrossDissolve) {
            self.loadChart(period: period, animated: true)
        }
    }

    // MARK: – Streak card

    private func buildStreakCard() -> UIView {
        let card  = CBTCard(accentColor: CBTColor.accent)
        let flame = UILabel.make(style: CBTFont.display, alignment: .center)
        flame.text = "🔥"

        let count = UILabel.make(style: CBTFont.largeTitle, color: CBTColor.textPrimary, alignment: .center)
        count.text = "7 days"

        let label = UILabel.make(style: CBTFont.caption, color: CBTColor.textSecondary, alignment: .center)
        label.text = "Current streak — keep it going!"

        card.add(flame, count, label)
        return card
    }

    // MARK: – Stats row

    private func buildStatsRow() -> UIView {
        let row = UIStackView()
        row.axis         = .horizontal
        row.distribution = .fillEqually
        row.spacing      = CBTSpacing.base
        row.translatesAutoresizingMaskIntoConstraints = false

        let stats: [(String, String, UIColor)] = [
            ("142",   "Points",    CBTColor.primary),
            ("12",    "Sessions",  CBTColor.accent),
            ("5",     "Games",     CBTColor.warning)
        ]

        stats.forEach { value, label, color in
            let card     = CBTCard()
            let valLabel = UILabel.make(style: CBTFont.title, color: color, alignment: .center)
            valLabel.text = value
            let lblLabel = UILabel.make(style: CBTFont.caption, color: CBTColor.textSecondary, alignment: .center)
            lblLabel.text = label
            card.add(valLabel, lblLabel)
            row.addArrangedSubview(card)
        }
        return row
    }

    // MARK: – Session history

    private func buildHistoryCard() -> UIView {
        let card  = CBTCard()
        let title = UILabel.make(style: CBTFont.headline)
        title.text = "Session History"
        card.add(title, historyRowsStack)
        return card
    }

    private func refreshHistoryRows() {
        historyRowsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        var records = SessionRecord.all
        if records.isEmpty { records = Self.syntheticHistory }

        for record in records.prefix(10) {
            historyRowsStack.addArrangedSubview(makeHistoryRow(record))
        }
    }

    private func makeHistoryRow(_ record: SessionRecord) -> UIView {
        let row = UIStackView()
        row.axis      = .horizontal
        row.alignment = .center
        row.spacing   = CBTSpacing.md

        let iconLbl = UILabel.make(style: CBTFont.title2)
        iconLbl.widthAnchor.constraint(equalToConstant: 32).isActive = true

        let detailStack = UIStackView()
        detailStack.axis    = .vertical
        detailStack.spacing = 2

        let nameLbl = UILabel.make(style: CBTFont.bodyMedium, color: CBTColor.textPrimary)
        let metaLbl = UILabel.make(style: CBTFont.caption, color: CBTColor.textSecondary)

        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short

        switch record.kind {
        case .chat(let duration):
            iconLbl.text = "💬"
            nameLbl.text = "Chat Session"
            let mins = Int(duration / 60)
            metaLbl.text = "\(formatter.string(from: record.date)) · \(mins) min"
        case .game(let name, let score):
            iconLbl.text = Self.gameEmoji(for: name)
            nameLbl.text = name
            metaLbl.text = "\(formatter.string(from: record.date)) · Score: \(score)"
        }

        detailStack.addArrangedSubview(nameLbl)
        detailStack.addArrangedSubview(metaLbl)

        row.addArrangedSubview(iconLbl)
        row.addArrangedSubview(detailStack)
        return row
    }

    private static func gameEmoji(for name: String) -> String {
        switch name {
        case "ADHD Training":       return "🎯"
        case "Panic Attack Relief": return "🌊"
        case "Anxiety Grounding":   return "🫁"
        default:                    return "🎮"
        }
    }

    private static let syntheticHistory: [SessionRecord] = {
        let now = Date()
        return [
            SessionRecord(kind: .chat(duration: 480),                         date: now - 3_600),
            SessionRecord(kind: .game(name: "Anxiety Grounding", score: 84),  date: now - 7_200),
            SessionRecord(kind: .chat(duration: 300),                         date: now - 86_400),
            SessionRecord(kind: .game(name: "ADHD Training",     score: 91),  date: now - 90_000),
            SessionRecord(kind: .chat(duration: 600),                         date: now - 172_800),
        ]
    }()

    // MARK: – Missions

    private static let goalEmoji: [String: String] = [
        "Reduce anxiety":       "🧘",
        "Manage stress":        "💆",
        "Improve mood":         "☀️",
        "Build resilience":     "💪",
        "Better sleep":         "🌙",
        "Overcome fears":       "🦁",
        "Positive thinking":    "✨",
        "Emotional regulation": "❤️",
        "Self-confidence":      "⭐",
        "Healthy habits":       "🌿",
    ]

    private func buildMissionsCard() -> UIView {
        let card  = CBTCard()
        let title = UILabel.make(style: CBTFont.headline)
        title.text = "My Missions"
        card.add(title)

        let goals = UserProfile.goals
        if goals.isEmpty {
            let empty = UILabel.make(style: CBTFont.body, color: CBTColor.textSecondary)
            empty.text = "Complete onboarding to set your goals."
            empty.numberOfLines = 0
            card.add(empty)
            return card
        }

        // Synthetic progress values that vary slightly across goals
        let progressValues: [CGFloat] = [0.45, 0.30, 0.55, 0.20, 0.40,
                                          0.35, 0.50, 0.25, 0.60, 0.35]

        for (index, goalTitle) in goals.enumerated() {
            let emoji = Self.goalEmoji[goalTitle] ?? "🎯"
            let progress = progressValues[index % progressValues.count]

            let row = UIStackView()
            row.axis    = .vertical
            row.spacing = CBTSpacing.xs

            let labelRow = UIStackView()
            labelRow.axis      = .horizontal
            labelRow.alignment = .center
            labelRow.spacing   = CBTSpacing.sm

            let emojiLbl = UILabel.make(style: CBTFont.body)
            emojiLbl.text = emoji

            let nameLbl = UILabel.make(style: CBTFont.bodyMedium, color: CBTColor.textPrimary)
            nameLbl.text = goalTitle

            let pctLbl = UILabel.make(style: CBTFont.caption, color: CBTColor.textSecondary)
            pctLbl.text = "\(Int(progress * 100))%"

            labelRow.addArrangedSubview(emojiLbl)
            labelRow.addArrangedSubview(nameLbl)
            labelRow.addArrangedSubview(UIView())   // spacer
            labelRow.addArrangedSubview(pctLbl)

            let bar = UIProgressView(progressViewStyle: .default)
            bar.progressTintColor = CBTColor.primary
            bar.trackTintColor    = CBTColor.border
            bar.layer.cornerRadius = 2
            bar.clipsToBounds     = true
            bar.setProgress(Float(progress), animated: false)
            bar.translatesAutoresizingMaskIntoConstraints = false
            bar.heightAnchor.constraint(equalToConstant: 6).isActive = true

            row.addArrangedSubview(labelRow)
            row.addArrangedSubview(bar)
            card.add(row)
        }

        return card
    }

    // MARK: – Achievements

    private func buildAchievementsCard() -> UIView {
        let card  = CBTCard()
        let title = UILabel.make(style: CBTFont.headline)
        title.text = "Achievements"
        card.add(title)

        let achievements: [(String, String, Bool)] = [
            ("🌱", "First Session",    true),
            ("💬", "5 Chats",          true),
            ("🎮", "Game Explorer",    true),
            ("🔥", "7-Day Streak",     false),
            ("🧠", "Thought Reframer", false)
        ]

        achievements.forEach { emoji, name, unlocked in
            let row = UIStackView()
            row.axis      = .horizontal
            row.spacing   = CBTSpacing.md
            row.alignment = .center

            let icon      = UILabel.make(style: CBTFont.title2)
            icon.text     = emoji
            icon.alpha    = unlocked ? 1 : 0.35

            let nameLabel = UILabel.make(style: CBTFont.bodyMedium,
                                         color: unlocked ? CBTColor.textPrimary : CBTColor.textTertiary)
            nameLabel.text = name

            row.addArrangedSubview(icon)
            row.addArrangedSubview(nameLabel)
            row.addArrangedSubview(UIView())
            row.addArrangedSubview(CBTBadge(text: unlocked ? "✓" : "Locked",
                                            color: unlocked ? CBTColor.success : CBTColor.textTertiary))
            card.add(row)
        }
        return card
    }
}
