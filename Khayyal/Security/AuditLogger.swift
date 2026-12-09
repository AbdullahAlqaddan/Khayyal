//
//  AuditLogger.swift
//  Khayyal – Security (Phase 4)
//
//  SR-06 Accountability, T-03 Repudiation.
//  Records who did what, when, and whether it succeeded:
//   1) to the unified system log (Xcode console / Console.app), with the
//      member ID marked private, and
//   2) to a local file: Application Support/Security/audit.log (JSON lines).
//  Passwords, hashes, tokens and medical details are NEVER logged.
//

import Foundation
import os

enum AuditEvent: String {
    case loginSuccess = "LOGIN_SUCCESS"
    case loginFailed = "LOGIN_FAILED"
    case loginBlockedLocked = "LOGIN_BLOCKED_LOCKED"
    case accountLocked = "ACCOUNT_LOCKED"
    case accountCreated = "ACCOUNT_CREATED"
    case weakPasswordRejected = "WEAK_PASSWORD_REJECTED"
    case logout = "LOGOUT"
    case sessionExpired = "SESSION_EXPIRED"
    case sessionMissing = "SESSION_MISSING"
    case horseAdded = "HORSE_ADDED"
    case horseDeleted = "HORSE_DELETED"
    case accessDenied = "ACCESS_DENIED"
    case listingCreated = "LISTING_CREATED"
    case listingRejected = "LISTING_REJECTED"
    case trainingRequestAccepted = "TRAINING_REQUEST_ACCEPTED"
    case trainingRequestRejected = "TRAINING_REQUEST_REJECTED"
    case inputRejected = "INPUT_REJECTED"
    case legacyRecordsClaimed = "LEGACY_RECORDS_CLAIMED"
    case internalError = "INTERNAL_ERROR"
}

struct AuditEntry: Codable {
    let time: String
    let actor: String
    let event: String
    let target: String
    let outcome: String
}

enum AuditLogger {
    private static let logger = Logger(subsystem: "psau-project.Khayyal", category: "security-audit")
    private static let maxFileBytes = 512 * 1024

    static var logFileURL: URL? {
        guard let base = try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask,
                                                      appropriateFor: nil, create: true) else { return nil }
        let folder = base.appendingPathComponent("Security", isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent("audit.log")
    }

    /// - Parameters:
    ///   - memberID: pass it when there is no session yet (login, lockout); otherwise the
    ///     signed-in member is used.
    static func log(_ event: AuditEvent, target: String = "-", success: Bool = true, memberID: String? = nil) {
        let actor = memberID ?? SessionManager.activeSession()?.memberID ?? "anonymous"
        let entry = AuditEntry(
            time: ISO8601DateFormatter().string(from: Date()),
            actor: actor,
            event: event.rawValue,
            target: sanitize(target),
            outcome: success ? "SUCCESS" : "FAILURE"
        )

        logger.notice("AUDIT \(entry.event, privacy: .public) outcome=\(entry.outcome, privacy: .public) actor=\(entry.actor, privacy: .private(mask: .hash)) target=\(entry.target, privacy: .private)")
        append(entry)
    }

    /// Logs an internal error without showing technical details to the user (SR-12).
    static func logError(_ context: String, _ error: Error) {
        logger.error("ERROR in \(context, privacy: .public): \(String(describing: error), privacy: .private)")
        log(.internalError, target: context, success: false)
    }

    // MARK: - File

    private static func sanitize(_ text: String) -> String {
        let singleLine = text.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\r", with: " ")
        return String(singleLine.prefix(60))
    }

    private static func append(_ entry: AuditEntry) {
        guard let url = logFileURL,
              var line = try? JSONEncoder().encode(entry) else { return }
        line.append(0x0A) // newline

        let fileManager = FileManager.default
        if let attributes = try? fileManager.attributesOfItem(atPath: url.path),
           let size = attributes[.size] as? Int, size > maxFileBytes {
            let old = url.deletingLastPathComponent().appendingPathComponent("audit.old.log")
            try? fileManager.removeItem(at: old)
            try? fileManager.moveItem(at: url, to: old)
        }

        if fileManager.fileExists(atPath: url.path), let handle = try? FileHandle(forWritingTo: url) {
            defer { try? handle.close() }
            _ = try? handle.seekToEnd()
            try? handle.write(contentsOf: line)
        } else {
            fileManager.createFile(atPath: url.path, contents: line,
                                   attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
        }
    }
}
