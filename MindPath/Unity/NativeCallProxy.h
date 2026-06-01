// NativeCallProxy.h
// ObjC protocol bridging Unity C# → iOS Swift via DllImport.
//
// To activate when UnityFramework.xcframework is embedded:
//   1. Add a bridging header (Build Settings → SWIFT_OBJC_BRIDGING_HEADER).
//   2. #import "NativeCallProxy.h" inside that bridging header.
//   3. Remove NativeCallsProtocol.swift — the ObjC-bridged version takes over.

#pragma once
#import <Foundation/Foundation.h>

@protocol NativeCallsProtocol <NSObject>
/// Invoked by Unity C# (via DllImport) when the player completes a session.
- (void)sessionCompleted:(int)score;
/// Invoked by Unity C# (via DllImport) when the player exits a session early.
- (void)sessionAborted;
@end

/// Registers the iOS-side delegate. Call immediately after
/// UnityFramework.getInstance()!.runEmbedded(...) returns.
void SetNativeCallsDelegate(id<NativeCallsProtocol> _Nullable delegate);
