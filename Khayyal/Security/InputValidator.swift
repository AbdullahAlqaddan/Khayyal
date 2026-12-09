//
//  InputValidator.swift
//  Khayyal – Security (Phase 4)
//
//  SR-07 Input Validation, T-07.
//  Allow-list validation (only expected characters and lengths are accepted)
//  for names, prices, passwords and images before anything is saved.
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

enum InputValidator {
    static let maxNameLength = 40
    static let maxImageBytes = 5 * 1024 * 1024     // 5 MB
    static let maxPrice = 100_000_000              // SAR
    static let minPasswordLength = 8
    static let maxPasswordLength = 64

    /// Letters (Arabic or English), digits, spaces and hyphen only.
    private static let namePattern = "^[\\p{L}\\p{N} \\-]+$"

    static func cleaned(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isValidName(_ value: String, required: Bool = true) -> Bool {
        let text = cleaned(value)
        if text.isEmpty { return !required }
        guard text.count <= maxNameLength else { return false }
        return text.range(of: namePattern, options: .regularExpression) != nil
    }

    /// Returns a safe Arabic message describing the first problem, or nil if the form is valid.
    static func validateHorseForm(name: String, fatherName: String, motherName: String,
                                  isGuest: Bool, ownerName: String) -> String? {
        if !isValidName(name) {
            return "اسم الخيل يجب أن يكون من 1 إلى \(maxNameLength) حرفاً (أحرف وأرقام فقط)"
        }
        if !isValidName(fatherName, required: false) || !isValidName(motherName, required: false) {
            return "اسم الأب أو الأم غير صالح (أحرف وأرقام فقط، بحد أقصى \(maxNameLength) حرفاً)"
        }
        if isGuest && !isValidName(ownerName) {
            return "يجب كتابة اسم المالك للخيل المستضاف (أحرف فقط، بحد أقصى \(maxNameLength) حرفاً)"
        }
        return nil
    }

    /// Accepts "50000", "50,000", "50,000 ر.س" or Arabic-Indic digits. Returns nil if invalid.
    static func normalizedPrice(_ raw: String) -> Int? {
        let stripped = raw
            .replacingOccurrences(of: "ر.س", with: "")
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "٬", with: "")
            .trimmingCharacters(in: .whitespaces)
        guard !stripped.isEmpty, stripped.count <= 9 else { return nil }

        var value = 0
        for character in stripped {
            guard character.isNumber, let digit = character.wholeNumberValue, digit < 10 else { return nil }
            value = value * 10 + digit
        }
        guard value > 0, value <= maxPrice else { return nil }
        return value
    }

    static func isValidPrice(_ raw: String) -> Bool { normalizedPrice(raw) != nil }

    /// Password policy for new accounts: 8–64 characters with at least one letter and one digit.
    static func isStrongPassword(_ password: String) -> Bool {
        guard (minPasswordLength...maxPasswordLength).contains(password.count) else { return false }
        let hasLetter = password.contains { $0.isLetter }
        let hasDigit = password.contains { $0.isNumber }
        return hasLetter && hasDigit
    }

    /// Image must be non-empty, at most 5 MB and decodable as an image.
    static func isAcceptableImage(_ data: Data) -> Bool {
        guard !data.isEmpty, data.count <= maxImageBytes else { return false }
        #if canImport(UIKit)
        return UIImage(data: data) != nil
        #else
        return true
        #endif
    }

    /// Integrity of the estimated value: drops medals with no championship name
    /// and duplicates created by pressing "إضافة البطولة" more than once.
    static func sanitizedMedals(_ medals: [String]) -> [String] {
        var seen = Set<String>()
        return medals.filter { medal in
            let trimmed = cleaned(medal)
            guard !trimmed.isEmpty, !trimmed.hasPrefix("-") else { return false }
            return seen.insert(trimmed).inserted
        }
    }
}

/// SR-12: generic, user-friendly messages. Technical details go only to the audit log.
enum SafeErrorMessages {
    static let invalidCredentials = "بيانات الدخول غير صحيحة"
    static let accountLocked = "تم إيقاف الدخول مؤقتاً بسبب محاولات خاطئة متكررة، حاول بعد 5 دقائق"
    static let weakPassword = "كلمة المرور يجب أن تكون 8 أحرف على الأقل وتحتوي على حرف ورقم"
    static let unexpected = "حدث خطأ غير متوقع، حاول مرة أخرى"
    static let saveFailed = "تعذر حفظ البيانات، حاول مرة أخرى"
    static let sessionExpired = "انتهت الجلسة، الرجاء تسجيل الدخول مرة أخرى"
    static let invalidImage = "الصورة غير صالحة أو حجمها أكبر من 5 ميجابايت"
    static let invalidPrice = "أدخل سعراً صحيحاً بالأرقام فقط (حتى 100,000,000 ر.س)"
    static let notAllowed = "لا تملك صلاحية تنفيذ هذا الإجراء"
}
