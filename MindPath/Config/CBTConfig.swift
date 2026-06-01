import Foundation

/// Replace the placeholder with your real Gemini API key.
/// Never commit a live key — use a secrets manager or Xcode environment variable in CI.
enum CBTConfig {
    static let geminiAPIKey = "AIzaSyAXWQc5OKMR0pi6g7H_PjnjL9ltDpi4CW0"
    static let geminiModel  = "gemini-2.0-flash-lite"
    static let geminiBaseURL = "https://generativelanguage.googleapis.com/v1beta/models"
}
