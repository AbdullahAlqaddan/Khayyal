//
//  AuthService.swift
//  Khayyal – Security (Phase 4)
//
//  SR-04 Authentication, SR-08 Password Security, T-01 / R-01 brute force.
//
//  Khayyal has no backend server, so accounts are local to this device:
//  the first successful sign-in with a new member ID registers that member
//  ID on this device (name + salted password hash). Later sign-ins must
//  match the stored name and password. After 5 wrong passwords the member
//  ID is locked for 5 minutes.
//

import Foundation

/// Stored in the Keychain under "account.<memberID>". Never contains the password.
struct AccountRecord: Codable {
    let memberID: String
    let displayName: String
    let salt: Data
    let passwordHash: Data
    let iterations: UInt32
    var failedAttempts: Int
    var lockedUntil: Date?
    let createdAt: Date
}

enum LoginResult {
    case success(accountCreated: Bool)
    case invalidCredentials
    case locked(until: Date)
    case weakPassword
    case unavailable
}

enum AuthService {
    static let maxFailedAttempts = 5
    static let lockoutDuration: TimeInterval = 5 * 60

    private static func accountKey(_ memberID: String) -> String { "account.\(memberID)" }

    static func login(name: String, memberID: String, password: String) -> LoginResult {
        let cleanName = InputValidator.cleaned(name)
        let cleanID = InputValidator.cleaned(memberID)
        let now = Date()

        // First sign-in with this member ID on this device: register it.
        guard var record = KeychainStore.loadCodable(AccountRecord.self, account: accountKey(cleanID)) else {
            return register(name: cleanName, memberID: cleanID, password: password)
        }

        // Lockout check happens BEFORE the password is checked.
        if let until = record.lockedUntil, until > now {
            AuditLogger.log(.loginBlockedLocked, target: "member", success: false, memberID: cleanID)
            return .locked(until: until)
        }

        let nameMatches = record.displayName.caseInsensitiveCompare(cleanName) == .orderedSame
        guard let candidate = PasswordHasher.hash(password: password, salt: record.salt, iterations: record.iterations) else {
            AuditLogger.log(.internalError, target: "password-hash", success: false, memberID: cleanID)
            return .unavailable
        }
        let passwordMatches = PasswordHasher.constantTimeEquals(candidate, record.passwordHash)

        guard nameMatches && passwordMatches else {
            record.failedAttempts += 1
            if record.failedAttempts >= maxFailedAttempts {
                let until = now.addingTimeInterval(lockoutDuration)
                record.lockedUntil = until
                record.failedAttempts = 0
                KeychainStore.saveCodable(record, account: accountKey(cleanID))
                AuditLogger.log(.loginFailed, target: "member", success: false, memberID: cleanID)
                AuditLogger.log(.accountLocked, target: "5 minutes", success: false, memberID: cleanID)
                return .locked(until: until)
            }
            KeychainStore.saveCodable(record, account: accountKey(cleanID))
            AuditLogger.log(.loginFailed, target: "attempt \(record.failedAttempts)/\(maxFailedAttempts)", success: false, memberID: cleanID)
            return .invalidCredentials
        }

        record.failedAttempts = 0
        record.lockedUntil = nil
        KeychainStore.saveCodable(record, account: accountKey(cleanID))

        guard SessionManager.start(memberID: cleanID) else { return .unavailable }
        AuditLogger.log(.loginSuccess, target: "member", memberID: cleanID)
        return .success(accountCreated: false)
    }

    private static func register(name: String, memberID: String, password: String) -> LoginResult {
        guard InputValidator.isStrongPassword(password) else {
            AuditLogger.log(.weakPasswordRejected, target: "register", success: false, memberID: memberID)
            return .weakPassword
        }
        guard let salt = PasswordHasher.makeSalt(),
              let hash = PasswordHasher.hash(password: password, salt: salt) else {
            AuditLogger.log(.internalError, target: "register", success: false, memberID: memberID)
            return .unavailable
        }

        let record = AccountRecord(
            memberID: memberID,
            displayName: name,
            salt: salt,
            passwordHash: hash,
            iterations: PasswordHasher.defaultIterations,
            failedAttempts: 0,
            lockedUntil: nil,
            createdAt: Date()
        )
        guard KeychainStore.saveCodable(record, account: accountKey(memberID)),
              SessionManager.start(memberID: memberID) else {
            AuditLogger.log(.internalError, target: "register", success: false, memberID: memberID)
            return .unavailable
        }
        AuditLogger.log(.accountCreated, target: "member", memberID: memberID)
        AuditLogger.log(.loginSuccess, target: "member", memberID: memberID)
        return .success(accountCreated: true)
    }
}
