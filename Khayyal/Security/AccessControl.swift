//
//  AccessControl.swift
//  Khayyal – Security (Phase 4)
//
//  SR-01 Confidentiality, SR-02 Integrity, SR-05 Authorization,
//  SR-11 Secure Database Access, T-02 / T-04 / T-08.
//
//  Khayyal has no server, so authorization is enforced at the data layer:
//  every Horse record carries the member ID of the account that created it
//  (Horse.ownerMemberID). Screens only receive records owned by the signed-in
//  member, and every change re-checks ownership. If there is no valid
//  session, nothing is returned (deny by default / fail securely).
//

import Foundation
import SwiftData

enum AccessControl {
    private static let legacyClaimKey = "security.legacyRecordsClaimed"

    static func currentMemberID() -> String? {
        SessionManager.activeSession()?.memberID
    }

    /// Records the signed-in member may view.
    static func visibleHorses(_ all: [Horse]) -> [Horse] {
        guard let memberID = currentMemberID() else { return [] }
        return all.filter { $0.ownerMemberID == memberID }
    }

    /// Records the signed-in member may list for sale (own horses, not hosted ones). T-08.
    static func listableHorses(_ all: [Horse]) -> [Horse] {
        visibleHorses(all).filter { !$0.isGuestTraining }
    }

    static func canModify(_ horse: Horse) -> Bool {
        guard let memberID = currentMemberID() else { return false }
        return horse.ownerMemberID == memberID
    }

    static func canList(_ horse: Horse) -> Bool {
        canModify(horse) && !horse.isGuestTraining
    }

    /// Sets the owner of a new record to the signed-in member.
    /// Returns false (and the caller must not save) when there is no valid session.
    @discardableResult
    static func assignOwner(_ horse: Horse) -> Bool {
        guard let memberID = currentMemberID() else { return false }
        horse.ownerMemberID = memberID
        return true
    }

    /// One-time migration: horses saved by the old version have no owner.
    /// They are given to the first member who signs in after the update,
    /// so existing data is not lost.
    static func claimUnownedRecords(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: legacyClaimKey),
              let memberID = currentMemberID() else { return }

        let all = (try? context.fetch(FetchDescriptor<Horse>())) ?? []
        let unowned = all.filter { $0.ownerMemberID.isEmpty }
        for horse in unowned { horse.ownerMemberID = memberID }

        do {
            if !unowned.isEmpty { try context.save() }
            UserDefaults.standard.set(true, forKey: legacyClaimKey)
            if !unowned.isEmpty {
                AuditLogger.log(.legacyRecordsClaimed, target: "\(unowned.count) records")
            }
        } catch {
            context.rollback()
            AuditLogger.log(.internalError, target: "legacy-claim", success: false)
        }
    }
}
