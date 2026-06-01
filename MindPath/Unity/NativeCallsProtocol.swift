import Foundation

// Swift mirror of the ObjC NativeCallsProtocol declared in NativeCallProxy.h.
// Delete this file and import NativeCallProxy.h via the bridging header once
// UnityFramework.xcframework is embedded — the ObjC-bridged version takes over.
protocol NativeCallsProtocol: AnyObject {
    func sessionCompleted(_ score: Int32)
    func sessionAborted()
}
