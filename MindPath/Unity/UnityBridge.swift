import UIKit

/// Thin wrapper around UnityFramework.
///
/// All UnityFramework calls are guarded by `#if canImport(UnityFramework)` so the
/// project compiles and runs without the framework present.
///
/// To activate when Shamil delivers UnityFramework.xcframework:
///   1. Embed the framework in the Xcode target (Frameworks, Libraries, and
///      Embedded Content — set to "Embed & Sign").
///   2. Add a bridging header (Build Settings → SWIFT_OBJC_BRIDGING_HEADER)
///      and `#import "NativeCallProxy.h"` inside it.
///   3. Delete `NativeCallsProtocol.swift` — the ObjC-bridged version takes over.
final class UnityBridge {

    static let shared = UnityBridge()
    private init() {}

    /// True once `runEmbedded()` has been called for the first time.
    /// Used by GamesCoordinator to distinguish cold start (≈1 840 ms) from
    /// warm start (≈310 ms).
    private(set) var isRunning = false

    // MARK: – Launch

    /// Starts the Unity runtime. Safe to call multiple times — Unity as a Library
    /// keeps the runtime alive for the entire process lifetime; subsequent calls
    /// are no-ops.
    func runEmbedded() {
        guard !isRunning else { return }
        isRunning = true
#if canImport(UnityFramework)
        let ufw = UnityFramework.getInstance()!
        ufw.setDataBundleId("com.unity3d.framework")
        ufw.runEmbedded(
            withArgc:       CommandLine.argc,
            argv:           CommandLine.unsafeArgv,
            appLaunchOpts:  nil
        )
#endif
    }

    // MARK: – Root view

    /// The UIView owned by the Unity runtime.
    /// In production: retrieve this after `runEmbedded()` returns and embed it
    /// inside `GameLaunchViewController`'s view hierarchy before calling
    /// `transitionToReady()`.
    var rootView: UIView? {
#if canImport(UnityFramework)
        return UnityFramework.getInstance()?.appController()?.rootView
#else
        return nil
#endif
    }

    // MARK: – Messaging

    /// JSON-encodes `params` and sends the result to a Unity GameObject via
    /// `UnityFramework.sendMessageToGO(withName:functionName:message:)`.
    ///
    /// - Parameters:
    ///   - object:   Target GameObject name in every Unity scene (e.g. `"GameBridge"`).
    ///   - function: The C# method name on that object (e.g. `"LoadScene"`).
    ///   - params:   Arbitrary key-value pairs; serialised as the method's string arg.
    ///
    /// Using JSON lets new parameters be added without changing the method signature.
    func sendMessage(to object: String, function: String, params: [String: Any] = [:]) {
        guard let data    = try? JSONSerialization.data(withJSONObject: params),
              let message = String(data: data, encoding: .utf8) else { return }
#if canImport(UnityFramework)
        UnityFramework.getInstance()?.sendMessageToGO(
            withName:     object,
            functionName: function,
            message:      message
        )
#endif
    }

    // MARK: – Delegate registration

    /// Registers the iOS-side `NativeCallsProtocol` delegate so Unity C# can invoke
    /// `sessionCompleted` and `sessionAborted` via DllImport.
    /// Calls the C function `SetNativeCallsDelegate` declared in `NativeCallProxy.h`.
    /// No-op until `UnityFramework.xcframework` is embedded.
    func registerDelegate(_ delegate: AnyObject) {
#if canImport(UnityFramework)
        SetNativeCallsDelegate(delegate)
#endif
    }
}
