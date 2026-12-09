//
//  SessionManager.swift
//  Khayyal – Security (Phase 4)
//
//  SR-09 Session Management.
//  - A random session token is created at sign-in and kept in the Keychain.
//  - The old "isLoggedIn" flag in UserDefaults is no longer trusted on its own:
//    protected screens open only when a valid Keychain session also exists.
//  - Sessions end on logout, after 15 minutes away from the app (idle), or
//    8 hours after sign-in (absolute limit).
//

import Foundation
import Security
import SwiftUI
import SwiftData
import Combine

struct SessionRecord: Codable {
    let token: String
    let memberID: String
    let createdAt: Date
    var lastActivity: Date
}

enum SessionManager {
    static let idleTimeout: TimeInterval = 15 * 60
    static let absoluteTimeout: TimeInterval = 8 * 60 * 60
    private static let sessionKey = "session.current"

    @discardableResult
    static func start(memberID: String) -> Bool {
        var bytes = [UInt8](repeating: 0, count: 32)
        guard SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes) == errSecSuccess else { return false }
        let now = Date()
        let record = SessionRecord(
            token: Data(bytes).base64EncodedString(),
            memberID: memberID,
            createdAt: now,
            lastActivity: now
        )
        return KeychainStore.saveCodable(record, account: sessionKey)
    }

    /// Returns the session only if it exists and has not expired.
    static func activeSession(now: Date = Date()) -> SessionRecord? {
        guard let record = KeychainStore.loadCodable(SessionRecord.self, account: sessionKey) else { return nil }
        if now.timeIntervalSince(record.lastActivity) > idleTimeout { return nil }
        if now.timeIntervalSince(record.createdAt) > absoluteTimeout { return nil }
        return record
    }

    static var hasValidSession: Bool { activeSession() != nil }

    /// Marks the session as recently used (only if it is still valid).
    static func touch() {
        guard var record = activeSession() else { return }
        record.lastActivity = Date()
        KeychainStore.saveCodable(record, account: sessionKey)
    }

    /// Called when the app believes a user is signed in but no valid session exists.
    static func invalidate() {
        let stale = KeychainStore.loadCodable(SessionRecord.self, account: sessionKey)
        KeychainStore.delete(account: sessionKey)
        if let stale {
            AuditLogger.log(.sessionExpired, target: "session", success: false, memberID: stale.memberID)
        } else {
            AuditLogger.log(.sessionMissing, target: "isLoggedIn flag without session", success: false, memberID: "anonymous")
        }
    }

    /// Normal logout. Does nothing if no session exists (e.g. already expired).
    static func end() {
        guard let record = KeychainStore.loadCodable(SessionRecord.self, account: sessionKey) else { return }
        AuditLogger.log(.logout, target: "session", memberID: record.memberID)
        KeychainStore.delete(account: sessionKey)
    }
}

/// Attached once to ContentView. Enforces the session rules app-wide without
/// changing any screen.
struct SessionGuard: ViewModifier {
    @AppStorage("isLoggedIn") private var isLoggedIn = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.modelContext) private var modelContext

    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    func body(content: Content) -> some View {
        content
            .onAppear { enforce() }
            .onChange(of: isLoggedIn) { _, loggedIn in
                if loggedIn {
                    enforce()
                } else {
                    SessionManager.end()   // logout button in MainDashboardView sets isLoggedIn = false
                }
            }
            .onChange(of: scenePhase) { _, phase in
                switch phase {
                case .active: enforce()
                case .background: SessionManager.touch()   // remember when the user left the app
                default: break
                }
            }
            .onReceive(timer) { _ in
                if scenePhase == .active { enforce() }
            }
    }

    private func enforce() {
        guard isLoggedIn else { return }
        if SessionManager.hasValidSession {
            SessionManager.touch()
            AccessControl.claimUnownedRecords(context: modelContext)
        } else {
            SessionManager.invalidate()
            isLoggedIn = false     // fail securely: back to the login screen
        }
    }
}
