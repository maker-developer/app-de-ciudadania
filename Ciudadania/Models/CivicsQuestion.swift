import Foundation

struct CivicsQuestion: Codable, Identifiable, Hashable {
    let number: Int
    let category: String
    let subcategory: String
    let question: String
    let questionEs: String
    let answers: [String]
    let localNote: String?
    let note: String?
    let explanationEs: String?
    let is6520: Bool
    let changesOverTime: Bool

    var id: Int { number }

    /// Questions whose answer depends on where the applicant lives.
    var isLocal: Bool { localNote != nil }

    var section: CivicsSection { CivicsSection(rawValue: category) ?? .government }

    var subcategoryEs: String {
        Self.subcategoryNames[subcategory] ?? subcategory
    }

    private static let subcategoryNames: [String: String] = [
        "A: Principles of American Government": "Principios del gobierno",
        "B: System of Government": "Sistema de gobierno",
        "C: Rights and Responsibilities": "Derechos y responsabilidades",
        "A: Colonial Period and Independence": "Época colonial e independencia",
        "B: 1800s": "El siglo XIX",
        "C: Recent American History and Other Important Historical Information": "Historia reciente",
        "A: Symbols": "Símbolos",
        "B: Holidays": "Días festivos",
    ]
}

enum CivicsSection: String, CaseIterable, Identifiable {
    case government = "American Government"
    case history = "American History"
    case symbols = "Symbols and Holidays"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .government: "Gobierno"
        case .history: "Historia"
        case .symbols: "Símbolos y festivos"
        }
    }

    var symbol: String {
        switch self {
        case .government: "building.columns.fill"
        case .history: "book.closed.fill"
        case .symbols: "flag.fill"
        }
    }
}

enum CivicsBank {
    static let all: [CivicsQuestion] = {
        guard let url = Bundle.main.url(forResource: "civics2025", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let questions = try? JSONDecoder().decode([CivicsQuestion].self, from: data)
        else {
            assertionFailure("No se pudo cargar civics2025.json")
            return []
        }
        return questions
    }()

    static let sourceURL = URL(string: "https://www.uscis.gov/sites/default/files/document/questions-and-answers/2025-Civics-Test-128-Questions-and-Answers.pdf")!
}

/// Rules of the 2025 civics test.
struct TestRules {
    let asked: Int
    let toPass: Int
    var maxWrong: Int { asked - toPass + 1 }

    static let standard = TestRules(asked: 20, toPass: 12)
    static let senior = TestRules(asked: 10, toPass: 6)
}
