import Foundation

/// Lightweight user-profile backed by UserDefaults.
/// Only stores non-sensitive preferences — no conversation data.
enum UserProfile {

    // MARK: – Auth gate

    static var isLoggedIn: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.loggedIn) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.loggedIn) }
    }

    // MARK: – Onboarding gate

    static var hasCompletedOnboarding: Bool {
        get { UserDefaults.standard.bool(forKey: Keys.onboardingDone) }
        set { UserDefaults.standard.set(newValue, forKey: Keys.onboardingDone) }
    }

    // MARK: – Profile fields

    static var name: String {
        get { UserDefaults.standard.string(forKey: Keys.name) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: Keys.name) }
    }

    static var goals: [String] {
        get { UserDefaults.standard.stringArray(forKey: Keys.goals) ?? [] }
        set { UserDefaults.standard.set(newValue, forKey: Keys.goals) }
    }

    // MARK: – Keys

    private enum Keys {
        static let loggedIn       = "cbt_user_logged_in"
        static let onboardingDone = "cbt_onboarding_complete"
        static let name           = "cbt_user_name"
        static let goals          = "cbt_user_goals"
    }

    // MARK: – Reset (for testing / account deletion)

    static func reset() {
        [Keys.loggedIn, Keys.onboardingDone, Keys.name, Keys.goals].forEach {
            UserDefaults.standard.removeObject(forKey: $0)
        }
    }
}
