//
//  PolisLogger.swift
//  swift-polis
//
//  Created by Ani Klekchyan on 22.11.25.

import Foundation
import Logging
import SoftwareEtudesLogging
import SoftwareEtudesCoreMessageDispatching

public enum PolisLogger {

    ///  If the user of `PolisLogger` needs to set the login file path to another path, set `logFileURL` before calling the setup method
    @MainActor public static var logFileURL: URL? = URL(string: "file:///tmp/polis.log")

    /// Setup logging - call once at app start
    /// - Parameters:
    ///   - subsystem: The subsystem identifier for OSLog (e.g., "com.polis.app")
    ///   - level: The minimum log level to capture
    ///   - logFileURL: Optional URL to a log file. If provided, logs will also be written to this file.
    ///   - includeConsole: If true, logs will also be printed to stdout (terminal). Default is false.
    ///   - includeOSLog: If true, logs will also be sent to OSLog (visible in Console.app). Default is false.
    @MainActor public static func setup(subsystem: String           = "org.polis.swift-polis",
                                        level: Logging.Logger.Level = .info,
                                        logFileURL: URL?            = nil,
                                        includeConsole: Bool        = false,
                                        includeOSLog: Bool          = false) {

        let actualLogFileURL: URL? = logFileURL ?? Self.logFileURL
        var dispatchers: [MessageDispatching] = []

        if includeOSLog { dispatchers.append(OSLogDispatcher(subsystem: subsystem, category: "swift-polis")) }

        if includeConsole { dispatchers.append(ConsoleDispatcher()) }

        if let fileURL = actualLogFileURL {
            let directory = fileURL.deletingLastPathComponent()
            do {
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                let fileDispatcher = try FileDispatcher(fileURL: fileURL)
                dispatchers.append(fileDispatcher)
            }
            catch { FileHandle.standardError.write(Data("PolisLogger: file logging disabled, could not set up \(fileURL.path): \(error)\n".utf8)) }
        }

        let handler = SoftwareEtudesLogging.Logger(logLevel: level, dispatchers: dispatchers)
        LoggingSystem.bootstrap { _ in handler }
    }

    /// Get a logger
    public static func logger(_ name: String = "default") -> Logging.Logger { Logging.Logger(label: name) }

    /// Posts termination notification to trigger logger flush.
    /// This is synchronous and intended for CLI termination.
    public static func flush(timeout: TimeInterval = 5.0) {
        // Post notification - SoftwareEtudes Logger will catch and flush
        NotificationCenter.default.post(name: SoftwareEtudesLogging.Logger.willTerminateNotification, object: nil)

        // Give async flush operations time to complete
        Thread.sleep(forTimeInterval: timeout)
    }
}
