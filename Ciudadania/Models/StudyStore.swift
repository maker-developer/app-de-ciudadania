import Foundation
import Observation

struct TestResult: Codable, Identifiable, Hashable {
    var id = UUID()
    let date: Date
    let correct: Int
    let wrong: Int
    let passed: Bool
    let senior: Bool
}

@Observable
final class StudyStore {
    private struct Snapshot: Codable {
        var levels: [Int: Int] = [:]
        var lastSeen: [Int: Date] = [:]
        var seniorMode = false
        var showSpanish = true
        var autoSpeak = false
        var localAnswers: [Int: String] = [:]
        var testHistory: [TestResult] = []
    }

    static let masteredLevel = 3
    static let maxLevel = 5

    private(set) var levels: [Int: Int]
    private(set) var lastSeen: [Int: Date]
    private(set) var testHistory: [TestResult]
    var seniorMode: Bool { didSet { save() } }
    var showSpanish: Bool { didSet { save() } }
    var autoSpeak: Bool { didSet { save() } }
    var localAnswers: [Int: String] { didSet { save() } }

    private let defaultsKey = "study.v1"

    init() {
        let snap: Snapshot
        if let data = UserDefaults.standard.data(forKey: defaultsKey),
           let decoded = try? JSONDecoder().decode(Snapshot.self, from: data) {
            snap = decoded
        } else {
            snap = Snapshot()
        }
        levels = snap.levels
        lastSeen = snap.lastSeen
        testHistory = snap.testHistory
        seniorMode = snap.seniorMode
        showSpanish = snap.showSpanish
        autoSpeak = snap.autoSpeak
        localAnswers = snap.localAnswers
    }

    private func save() {
        let snap = Snapshot(levels: levels, lastSeen: lastSeen, seniorMode: seniorMode,
                            showSpanish: showSpanish, autoSpeak: autoSpeak,
                            localAnswers: localAnswers, testHistory: testHistory)
        if let data = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(data, forKey: defaultsKey)
        }
    }

    // MARK: - Pool

    /// Questions the learner must study: all 128, or the 20 marked for the 65/20 rule.
    var pool: [CivicsQuestion] {
        seniorMode ? CivicsBank.all.filter(\.is6520) : CivicsBank.all
    }

    var rules: TestRules { seniorMode ? .senior : .standard }

    func level(of q: CivicsQuestion) -> Int { levels[q.number] ?? 0 }
    func isMastered(_ q: CivicsQuestion) -> Bool { level(of: q) >= Self.masteredLevel }
    func isNew(_ q: CivicsQuestion) -> Bool { lastSeen[q.number] == nil }

    var masteredCount: Int { pool.filter(isMastered).count }
    var newCount: Int { pool.filter(isNew).count }
    var learningCount: Int { pool.count - masteredCount - newCount }
    var progress: Double { pool.isEmpty ? 0 : Double(masteredCount) / Double(pool.count) }

    func mastered(in section: CivicsSection) -> (done: Int, total: Int) {
        let qs = pool.filter { $0.section == section }
        return (qs.filter(isMastered).count, qs.count)
    }

    // MARK: - Recording

    func record(_ q: CivicsQuestion, knewIt: Bool) {
        let current = level(of: q)
        levels[q.number] = knewIt ? min(current + 1, Self.maxLevel) : 0
        lastSeen[q.number] = Date()
        save()
    }

    func recordTest(correct: Int, wrong: Int, passed: Bool) {
        testHistory.insert(TestResult(date: Date(), correct: correct, wrong: wrong,
                                      passed: passed, senior: seniorMode), at: 0)
        if testHistory.count > 50 { testHistory.removeLast(testHistory.count - 50) }
        save()
    }

    func resetProgress() {
        levels = [:]
        lastSeen = [:]
        testHistory = []
        save()
    }

    // MARK: - Decks

    /// A study deck that favours weak and long-unseen questions.
    func smartDeck(section: CivicsSection? = nil, size: Int = 10) -> [CivicsQuestion] {
        let source = pool.filter { section == nil || $0.section == section }
        let ranked = source.shuffled().sorted { a, b in
            let la = level(of: a), lb = level(of: b)
            if la != lb { return la < lb }
            return (lastSeen[a.number] ?? .distantPast) < (lastSeen[b.number] ?? .distantPast)
        }
        return Array(ranked.prefix(size)).shuffled()
    }

    func testDeck() -> [CivicsQuestion] {
        Array(pool.shuffled().prefix(rules.asked))
    }

    func answers(for q: CivicsQuestion) -> [String] {
        if q.isLocal {
            if let mine = localAnswers[q.number]?.trimmingCharacters(in: .whitespacesAndNewlines), !mine.isEmpty {
                return [mine]
            }
            return []
        }
        return q.answers
    }
}
