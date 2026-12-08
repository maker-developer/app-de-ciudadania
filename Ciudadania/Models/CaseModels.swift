import Foundation
import SwiftUI

struct CaseHistoryEntry: Codable, Hashable {
    let date: String?
    let textEn: String?
    let textEs: String?
}

struct CaseSnapshot: Codable, Hashable {
    let receiptNumber: String
    let formType: String?
    let submittedDate: String?
    let modifiedDate: String?
    let titleEn: String?
    let titleEs: String?
    let descriptionEn: String?
    let descriptionEs: String?
    let history: [CaseHistoryEntry]
    let isDemo: Bool
    let fetchedAt: Date

    var title: String { titleEs ?? titleEn ?? "Estado no disponible" }
    var detail: String? { descriptionEs ?? descriptionEn }

    var modified: Date? { CaseDates.parse(modifiedDate) }
    var submitted: Date? { CaseDates.parse(submittedDate) }

    var tone: CaseTone { CaseTone(statusText: titleEn ?? titleEs ?? "") }
}

struct TrackedCase: Codable, Identifiable, Hashable {
    var id: String { receiptNumber }
    let receiptNumber: String
    var nickname: String
    var snapshot: CaseSnapshot?
    var lastError: String?
    let addedAt: Date

    var displayName: String {
        nickname.isEmpty ? (snapshot?.formType.map { "Formulario \($0)" } ?? "Mi caso") : nickname
    }
}

enum CaseTone {
    case positive, warning, negative, neutral

    init(statusText: String) {
        let s = statusText.lowercased()
        if ["approved", "aprobad", "delivered", "entregad", "oath", "juramento", "card was produced", "produced", "card is being", "welcome notice"].contains(where: s.contains) {
            self = .positive
        } else if ["denied", "negad", "rejected", "rechazad", "terminated", "revoked", "withdrawal"].contains(where: s.contains) {
            self = .negative
        } else if ["request for", "evidence", "evidencia", "intent to deny", "returned", "devuelt", "interview was", "rescheduled", "reprogramad"].contains(where: s.contains) {
            self = .warning
        } else {
            self = .neutral
        }
    }

    var color: Color {
        switch self {
        case .positive: .green
        case .warning: .orange
        case .negative: .red
        case .neutral: .accentColor
        }
    }

    var symbol: String {
        switch self {
        case .positive: "checkmark.circle.fill"
        case .warning: "exclamationmark.circle.fill"
        case .negative: "xmark.octagon.fill"
        case .neutral: "clock.fill"
        }
    }
}

enum CaseDates {
    private static let formats = ["MM-dd-yyyy HH:mm:ss", "yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd HH:mm:ss", "MM-dd-yyyy", "yyyy-MM-dd"]

    private static let parsers: [DateFormatter] = formats.map { format in
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "America/New_York")
        f.dateFormat = format
        return f
    }

    static func parse(_ raw: String?) -> Date? {
        guard let raw = raw?.trimmingCharacters(in: .whitespaces), !raw.isEmpty else { return nil }
        if let d = try? Date(raw, strategy: .iso8601) { return d }
        for p in parsers { if let d = p.date(from: raw) { return d } }
        return nil
    }

    static func display(_ raw: String?) -> String? {
        guard let raw else { return nil }
        guard let date = parse(raw) else { return raw }
        return date.formatted(.dateTime.day().month(.wide).year().locale(Locale(identifier: "es")))
    }
}

enum ReceiptNumber {
    static let demo = "DEMO123456789"

    /// Uppercases and strips spaces and dashes.
    static func normalize(_ raw: String) -> String {
        raw.uppercased().filter { $0.isLetter || $0.isNumber }
    }

    static func isValid(_ receipt: String) -> Bool {
        if receipt == demo { return true }
        return receipt.range(of: "^[A-Z]{3}[0-9]{10}$", options: .regularExpression) != nil
    }
}
