import UIKit

// MARK: – Goal model

private struct Goal {
    let title: String
    let icon:  String
    let color: UIColor
}

// MARK: – OnboardingGoalsViewController

final class OnboardingGoalsViewController: UIViewController {

    var onNext: (() -> Void)?

    private let goals: [Goal] = [
        Goal(title: "Reduce anxiety",       icon: "🧘", color: UIColor(hex: "#8B5CF6")),
        Goal(title: "Manage stress",         icon: "💆", color: UIColor(hex: "#0EA5E9")),
        Goal(title: "Improve mood",          icon: "☀️", color: UIColor(hex: "#F59E0B")),
        Goal(title: "Build resilience",      icon: "💪", color: UIColor(hex: "#10B981")),
        Goal(title: "Better sleep",          icon: "🌙", color: UIColor(hex: "#6366F1")),
        Goal(title: "Overcome fears",        icon: "🦁", color: UIColor(hex: "#EF4444")),
        Goal(title: "Positive thinking",     icon: "✨", color: UIColor(hex: "#F97316")),
        Goal(title: "Emotional regulation",  icon: "❤️", color: UIColor(hex: "#EC4899")),
        Goal(title: "Self-confidence",       icon: "⭐", color: UIColor(hex: "#3B82F6")),
        Goal(title: "Healthy habits",        icon: "🌿", color: UIColor(hex: "#059669")),
    ]

    private var selectedTitles: Set<String> = []

    // MARK: – Subviews

    private let progressView   = OnboardingProgressView(steps: 4)
    private let iconLabel      = UILabel()
    private let titleLabel     = UILabel()
    private let subtitleLabel  = UILabel()
    private lazy var collectionView: UICollectionView = {
        let cv = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
        cv.backgroundColor         = .clear
        cv.isScrollEnabled         = false
        cv.allowsMultipleSelection = true
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.register(GoalChipCell.self, forCellWithReuseIdentifier: GoalChipCell.reuseID)
        cv.dataSource = self
        cv.delegate   = self
        return cv
    }()
    private let continueButton = CBTButton(title: "Continue", style: .primary)
    private var cvHeightConstraint: NSLayoutConstraint?

    // MARK: – Layout factory

    private func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension:  .fractionalWidth(0.5),
            heightDimension: .absolute(60)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        item.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: CBTSpacing.xs, bottom: 0, trailing: CBTSpacing.xs)

        let groupSize = NSCollectionLayoutSize(
            widthDimension:  .fractionalWidth(1),
            heightDimension: .absolute(60)
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item, item])

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = CBTSpacing.sm

        return UICollectionViewCompositionalLayout(section: section)
    }

    // MARK: – Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = CBTColor.background
        buildUI()
        progressView.setStep(2)
        updateButton()
    }

    // MARK: – UI

    private func buildUI() {
        progressView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(progressView)

        iconLabel.text          = "🎯"
        iconLabel.font          = UIFont.systemFont(ofSize: 60)
        iconLabel.textAlignment = .center
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.text          = "What are your goals?"
        titleLabel.font          = CBTFont.largeTitle
        titleLabel.textColor     = CBTColor.textPrimary
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        subtitleLabel.text          = "Pick all that apply — we'll tailor your journey"
        subtitleLabel.font          = CBTFont.subhead
        subtitleLabel.textColor     = CBTColor.textSecondary
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 2
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        continueButton.addTarget(self, action: #selector(didTapContinue), for: .touchUpInside)
        continueButton.translatesAutoresizingMaskIntoConstraints = false

        [progressView, iconLabel, titleLabel, subtitleLabel, collectionView, continueButton]
            .forEach { view.addSubview($0) }

        // 5 rows × 60pt + 4 gaps × 8pt
        let rows = Int(ceil(Double(goals.count) / 2.0))
        let estimatedHeight = CGFloat(rows) * 60 + CGFloat(rows - 1) * CGFloat(CBTSpacing.sm)
        let cvHeight = collectionView.heightAnchor.constraint(equalToConstant: estimatedHeight)
        cvHeightConstraint = cvHeight

        NSLayoutConstraint.activate([
            progressView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: CBTSpacing.base),
            progressView.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            iconLabel.topAnchor.constraint(equalTo: progressView.bottomAnchor, constant: CBTSpacing.xxxl),
            iconLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            titleLabel.topAnchor.constraint(equalTo: iconLabel.bottomAnchor, constant: CBTSpacing.lg),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: CBTSpacing.sm),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),

            collectionView.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: CBTSpacing.xl),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.base),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.base),
            cvHeight,

            continueButton.topAnchor.constraint(equalTo: collectionView.bottomAnchor, constant: CBTSpacing.xl),
            continueButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: CBTSpacing.xl),
            continueButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -CBTSpacing.xl),
            continueButton.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -CBTSpacing.xl)
        ])
    }

    // MARK: – State

    private func updateButton() {
        let valid = !selectedTitles.isEmpty
        continueButton.isEnabled = valid
        continueButton.alpha     = valid ? 1 : 0.45
    }

    // MARK: – Actions

    @objc private func didTapContinue() {
        guard !selectedTitles.isEmpty else { return }
        UserProfile.goals = Array(selectedTitles)
        onNext?()
    }
}

// MARK: – UICollectionViewDataSource

extension OnboardingGoalsViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        goals.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let goal = goals[indexPath.item]
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: GoalChipCell.reuseID, for: indexPath) as! GoalChipCell
        cell.configure(goal: goal, selected: selectedTitles.contains(goal.title))
        return cell
    }
}

// MARK: – UICollectionViewDelegate

extension OnboardingGoalsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        selectedTitles.insert(goals[indexPath.item].title)
        (collectionView.cellForItem(at: indexPath) as? GoalChipCell)?.setChipSelected(true)
        updateButton()
    }

    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        selectedTitles.remove(goals[indexPath.item].title)
        (collectionView.cellForItem(at: indexPath) as? GoalChipCell)?.setChipSelected(false)
        updateButton()
    }
}

// MARK: – GoalChipCell

private final class GoalChipCell: UICollectionViewCell {
    static let reuseID = "GoalChipCell"

    private let iconLabel  = UILabel()
    private let textLabel  = UILabel()
    private var chipColor: UIColor = CBTColor.primary

    override init(frame: CGRect) {
        super.init(frame: frame)

        iconLabel.font  = UIFont.systemFont(ofSize: 18)
        iconLabel.setContentHuggingPriority(.required, for: .horizontal)
        iconLabel.translatesAutoresizingMaskIntoConstraints = false

        textLabel.font          = CBTFont.captionBold
        textLabel.adjustsFontSizeToFitWidth = true
        textLabel.minimumScaleFactor        = 0.8
        textLabel.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [iconLabel, textLabel])
        stack.axis      = .horizontal
        stack.spacing   = CBTSpacing.xs
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: CBTSpacing.md),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -CBTSpacing.md)
        ])

        contentView.layer.cornerRadius  = CBTRadius.md
        contentView.layer.borderWidth   = 1.5
        contentView.layer.masksToBounds = true
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(goal: Goal, selected: Bool) {
        iconLabel.text = goal.icon
        textLabel.text = goal.title
        chipColor      = goal.color
        applyStyle(selected: selected, animated: false)
    }

    func setChipSelected(_ selected: Bool) {
        applyStyle(selected: selected, animated: true)
    }

    private func applyStyle(selected: Bool, animated: Bool) {
        let block: () -> Void = {
            if selected {
                self.contentView.backgroundColor   = self.chipColor.withAlphaComponent(0.18)
                self.contentView.layer.borderColor = self.chipColor.cgColor
                self.textLabel.textColor           = self.chipColor
                self.transform = CGAffineTransform(scaleX: 1.03, y: 1.03)
            } else {
                self.contentView.backgroundColor   = UIColor.white
                self.contentView.layer.borderColor = CBTColor.border.cgColor
                self.textLabel.textColor           = CBTColor.textSecondary
                self.transform = .identity
            }
        }
        animated
            ? UIView.animate(withDuration: 0.18, delay: 0, options: [.allowUserInteraction], animations: block)
            : block()
    }
}
