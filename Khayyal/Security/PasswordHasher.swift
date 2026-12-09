//
//  PasswordHasher.swift
//  Khayyal – Security (Phase 4)
//
//  SR-08: Passwords are never stored. Only a PBKDF2-HMAC-SHA256 hash with a
//  random 16-byte salt per account is kept (in the Keychain).
//  Iteration count follows the OWASP Password Storage Cheat Sheet value for
//  PBKDF2-HMAC-SHA256 (600,000).
//

import Foundation
import Security
import CommonCrypto

enum PasswordHasher {
    static let defaultIterations: UInt32 = 600_000
    static let saltLength = 16
    static let keyLength = 32

    /// Cryptographically secure random salt.
    static func makeSalt() -> Data? {
        var bytes = [UInt8](repeating: 0, count: saltLength)
        let status = SecRandomCopyBytes(kSecRandomDefault, saltLength, &bytes)
        return status == errSecSuccess ? Data(bytes) : nil
    }

    /// Derives a 32-byte key from the password and salt.
    static func hash(password: String, salt: Data, iterations: UInt32 = defaultIterations) -> Data? {
        let saltBytes = [UInt8](salt)
        let passwordLength = password.utf8.count
        var derived = [UInt8](repeating: 0, count: keyLength)

        let status = CCKeyDerivationPBKDF(
            CCPBKDFAlgorithm(kCCPBKDF2),
            password, passwordLength,
            saltBytes, saltBytes.count,
            CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
            iterations,
            &derived, keyLength
        )
        guard Int(status) == Int(kCCSuccess) else { return nil }
        return Data(derived)
    }

    /// Compares two hashes in constant time (no early exit), so the time taken
    /// does not reveal how many bytes matched.
    static func constantTimeEquals(_ lhs: Data, _ rhs: Data) -> Bool {
        let a = [UInt8](lhs)
        let b = [UInt8](rhs)
        guard a.count == b.count else { return false }
        var difference: UInt8 = 0
        for index in 0..<a.count {
            difference |= a[index] ^ b[index]
        }
        return difference == 0
    }
}
