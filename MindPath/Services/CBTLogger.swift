import os.log

/// Centralised loggers — filter in Xcode console by subsystem "com.elnurvalizada.CBTMaster"
/// or by category (speech, risk, chat).
enum CBTLogger {
    static let speech = Logger(subsystem: "com.elnurvalizada.CBTMaster", category: "speech")
    static let risk   = Logger(subsystem: "com.elnurvalizada.CBTMaster", category: "risk")
    static let chat   = Logger(subsystem: "com.elnurvalizada.CBTMaster", category: "chat")
}
