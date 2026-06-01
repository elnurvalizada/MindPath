import UIKit
import AVFoundation

final class GamesCoordinator: Coordinator, NativeCallsProtocol {

    let navigationController = UINavigationController()

    private let unity = UnityBridge.shared

    private var activeLaunchVC: GameLaunchViewController?
    private var currentGameID:  String?

    // Maps Gemini game IDs → Unity scene names and display names.
    private static let sceneMap: [String: String] = [
        "adhd":         "ADHDScene",
        "panic_attack": "PanicScene",
        "anxiety":      "AnxietyScene",
    ]
    private static let nameMap: [String: String] = [
        "adhd":         "ADHD Training",
        "panic_attack": "Panic Attack Relief",
        "anxiety":      "Anxiety Grounding",
    ]

    // MARK: – Coordinator

    func start() {
        let vc = GamesViewController()
        vc.coordinator = self
        navigationController.setViewControllers([vc], animated: false)
        navigationController.tabBarItem = UITabBarItem(
            title: "Games",
            image: UIImage(systemName: "gamecontroller"),
            selectedImage: UIImage(systemName: "gamecontroller.fill")
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleLaunchNotification(_:)),
            name: .launchGame,
            object: nil
        )
    }

    // MARK: – Launch (path 1: Games tab "Play" button)

    func launch(gameID: String, from presentingVC: UIViewController) {
        let sceneName = Self.sceneMap[gameID] ?? gameID
        let gameName  = Self.nameMap[gameID]  ?? "Mini-Game"
        currentGameID = gameID

        let loadingVC = GameLaunchViewController(gameName: gameName)
        loadingVC.modalPresentationStyle = .fullScreen
        loadingVC.onComplete = { [weak self] score in self?.sessionCompleted(score) }
        loadingVC.onAbort    = { [weak self] in self?.sessionAborted() }
        activeLaunchVC = loadingVC

        presentingVC.present(loadingVC, animated: true)
        suspendAudioSession()

        // Cold start ≈ 1 840 ms (runtime not yet resident).
        // Warm start ≈ 310 ms  (runtime already loaded into process memory).
        let delay: TimeInterval = unity.isRunning ? 0.31 : 1.84

        unity.runEmbedded()
        unity.registerDelegate(self)

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self, weak loadingVC] in
            guard let self else { return }

            // Production: embed unity.rootView inside loadingVC before this call.
            // Example:
            //   if let unityView = self.unity.rootView {
            //       loadingVC?.embedUnityView(unityView)
            //   }

            self.unity.sendMessage(
                to:       "GameBridge",
                function: "LoadScene",
                params:   self.sceneParams(for: gameID, sceneName: sceneName)
            )
            loadingVC?.transitionToReady()
        }
    }

    // MARK: – Launch (path 2: AI game recommendation card in Chat tab)

    @objc private func handleLaunchNotification(_ note: Notification) {
        guard let gameID = note.userInfo?["gameID"] as? String else { return }

        // Present from whichever view controller is currently on screen.
        guard let scene  = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = scene.windows.first(where: \.isKeyWindow) else { return }
        var top: UIViewController = window.rootViewController!
        while let presented = top.presentedViewController { top = presented }

        launch(gameID: gameID, from: top)
    }

    // MARK: – Scene parameters

    /// Builds the JSON params dict sent to Unity's GameBridge.LoadScene method.
    /// The panic attack game supports a configurable breathing cycle count;
    /// all other games use their internal defaults.
    private func sceneParams(for gameID: String, sceneName: String) -> [String: Any] {
        var params: [String: Any] = ["scene": sceneName]
        if gameID == "panic_attack" {
            params["cycles"] = 5
        }
        return params
    }

    // MARK: – NativeCallsProtocol

    /// Called by Unity C# via DllImport when the player completes a session.
    func sessionCompleted(_ score: Int32) {
        let name   = Self.nameMap[currentGameID ?? ""] ?? "Mini-Game"
        let record = SessionRecord(kind: .game(name: name, score: Int(score)))
        SessionRecord.append(record)

        activeLaunchVC?.dismiss(animated: true)
        activeLaunchVC = nil
        currentGameID  = nil

        restoreAudioSession()
        NotificationCenter.default.post(name: .gameDone, object: nil)
    }

    /// Called by Unity C# via DllImport when the player exits a session early.
    func sessionAborted() {
        activeLaunchVC?.dismiss(animated: true)
        activeLaunchVC = nil
        currentGameID  = nil
        restoreAudioSession()
    }

    // MARK: – AVAudioSession handoff

    /// Deactivates the iOS audio session before handing control to Unity's audio engine.
    private func suspendAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false,
              options: .notifyOthersOnDeactivation)
    }

    /// Restores the iOS audio session in playAndRecord mode after Unity returns control.
    private func restoreAudioSession() {
        let s = AVAudioSession.sharedInstance()
        try? s.setCategory(.playAndRecord, mode: .default,
                            options: [.defaultToSpeaker, .allowBluetooth])
        try? s.setActive(true)
    }
}
