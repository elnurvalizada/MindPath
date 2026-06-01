# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

CBTMaster is an iOS mental health assistant that combines a guardrailed AI chatbot with CBT-themed Unity mini-games. It is **not a therapy replacement** — the app explicitly warns users and escalates to professional/emergency resources when severe risk signals are detected.

Three principal modules:
1. **iOS Application Layer** (UIKit, Swift) — chat UI, voice I/O, onboarding, progress tracking
2. **Unity Mini-Games Module** — CBT-based serious games embedded via Unity as a Library
3. **AI & Safety Backend** (Cloud) — Google Gemini 2.5 Flash-Lite with safety guardrails and 7-day retention

- **Bundle ID:** `com.elnurvalizada.CBTMaster`
- **Deployment target:** iOS 26.2+ | **Xcode:** 26.3 | **Swift:** 5.0

## Build & Run

No package manager is configured yet. Open in Xcode directly:

```bash
open CBTMaster.xcodeproj
```

Standard Xcode shortcuts: `Cmd+B` (build), `Cmd+R` (run), `Cmd+U` (test).

When Unity as a Library is integrated, the Unity-generated Xcode project must be embedded and the workspace (`.xcworkspace`) used instead of `.xcodeproj`.

## Architecture

### iOS Layer (UIKit / MVC)

- **`AppDelegate.swift`** — `@main` entry, app lifecycle
- **`SceneDelegate.swift`** — scene session management (iOS 13+ multi-window)
- **`ViewController.swift`** — root view controller; subclass/extend for each screen

New Swift files dropped into `CBTMaster/` are auto-included in the target (file-system synchronized groups — no pbxproj edits needed).

Key UIKit responsibilities:
- **Chat interface** — text messages to/from Gemini backend over HTTPS
- **Voice input (STT):** `SFSpeechRecognizer` — requires microphone + speech recognition permissions
- **Voice output (TTS):** `AVSpeechSynthesizer`
- **Audio session:** `AVAudioSession` — must be configured carefully so mic capture and Unity game audio don't conflict
- **Progress tracking** — points, streaks, achievements surfaced in native UI
- **Onboarding** — includes mandatory "not therapy / not diagnosis" disclaimer

### Unity Mini-Games (Unity as a Library)

Unity scenes are launched from native Swift code and return control back to UIKit on completion. Each mini-game maps to a specific CBT coping skill (e.g., breathing/grounding for panic, attention-regulation drills, cognitive reframing tasks).

Swift ↔ Unity C# interop is used to:
- Report gameplay completion and reward unlocks to the native layer
- Trigger exercises from the chat/AI layer
- Manage foreground/background lifecycle transitions safely

Audio coordination between `AVAudioSession` (voice chat) and Unity audio must be explicitly managed at transition points.

### AI & Safety Backend (Cloud)

- **Model:** `gemini-2.5-flash-lite` via Google Gemini API
- **System prompt guardrails:** restrict responses to psychoeducation, coping guidance, motivational support, and reflection prompts — no diagnosis, no treatment prescription, no claims of clinical authority
- **Safety settings:** Gemini's built-in safety filters configured to block/restrict harmful content, with extra backend policy checks
- **Risk detection (non-diagnostic):**
  - Text signals: distress keywords, hopelessness cues, panic markers, heuristic + lightweight classifier
  - Voice signals: paralinguistic cues (speech rate, pauses) used as supporting context only
- **Escalation policy:** On significant warning signals (self-harm intent, acute crisis language), the assistant stops coaching and directs the user to professional/emergency services
- **Data retention:** Conversation text and risk metadata stored for exactly 7 days, then auto-deleted via TTL; audio is never stored

## Swift Concurrency Notes

The project has non-default Swift settings:
- `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` — all types are implicitly `@MainActor`
- `SWIFT_APPROACHABLE_CONCURRENCY = YES` — stricter concurrency checking

Be explicit about actor isolation when writing background network calls or async tasks.

## Safety & Compliance Constraints

The app must always:
- Display the "not therapy / not diagnosis" disclaimer prominently during onboarding
- Escalate to professional help recommendations (not continued coaching) when severe risk signals arise
- Respect the 7-day auto-deletion policy — never persist conversation data beyond this window
- Keep all UI and assistant prompts in English only
