import Foundation

enum CaseLookupError: LocalizedError {
    case server(String)
    case network
    case badResponse

    var errorDescription: String? {
        switch self {
        case .server(let message): message
        case .network: "No hay conexión. Revisa tu internet e inténtalo de nuevo."
        case .badResponse: "Recibimos una respuesta inesperada. Inténtalo más tarde."
        }
    }
}

/// Looks up a case through the app's API, which holds the USCIS credentials.
struct CaseService {
    static let baseURL = URL(string: "https://becoming-american-api.flow-api.workers.dev")!

    func lookup(_ receipt: String) async throws -> CaseSnapshot {
        var request = URLRequest(url: Self.baseURL.appendingPathComponent("v1/cases/status"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 25
        request.httpBody = try JSONSerialization.data(withJSONObject: ["receiptNumber": receipt])

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw CaseLookupError.network
        }

        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0

        guard (200..<300).contains(status), let root = json else {
            if let message = json?["message"] as? String { throw CaseLookupError.server(message) }
            if status == 429 { throw CaseLookupError.server("Demasiadas consultas seguidas. Espera un minuto.") }
            throw CaseLookupError.badResponse
        }
        return Self.parse(root, receipt: receipt)
    }

    static func parse(_ root: [String: Any], receipt: String) -> CaseSnapshot {
        let casePayload = root["case"] as? [String: Any] ?? root
        let s = casePayload["case_status"] as? [String: Any] ?? casePayload

        func str(_ keys: String...) -> String? {
            for key in keys {
                if let v = s[key] as? String, !v.trimmingCharacters(in: .whitespaces).isEmpty { return v }
            }
            return nil
        }

        let rawHistory = (s["hist_case_status"] as? [[String: Any]]) ?? []
        let history = rawHistory.map { item in
            CaseHistoryEntry(
                date: item["date"] as? String,
                textEn: (item["completed_text_en"] as? String) ?? (item["text_en"] as? String),
                textEs: (item["completed_text_es"] as? String) ?? (item["text_es"] as? String)
            )
        }

        return CaseSnapshot(
            receiptNumber: str("receiptNumber", "receipt_number") ?? receipt,
            formType: str("formType", "form_type"),
            submittedDate: str("submittedDate", "submitted_date"),
            modifiedDate: str("modifiedDate", "modified_date"),
            titleEn: str("current_case_status_text_en", "status"),
            titleEs: str("current_case_status_text_es"),
            descriptionEn: str("current_case_status_desc_en", "description"),
            descriptionEs: str("current_case_status_desc_es"),
            history: history,
            isDemo: (root["demo"] as? Bool) ?? false,
            fetchedAt: Date()
        )
    }
}
