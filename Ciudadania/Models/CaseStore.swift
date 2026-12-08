import Foundation
import Observation

@Observable
final class CaseStore {
    private(set) var cases: [TrackedCase] = []
    private(set) var refreshing: Set<String> = []

    private let service = CaseService()
    private let fileURL: URL = {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent("cases.json")
    }()

    init() {
        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONDecoder().decode([TrackedCase].self, from: data) {
            cases = saved
        }
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(cases) else { return }
        try? data.write(to: fileURL, options: [.atomic, .completeFileProtection])
    }

    func contains(_ receipt: String) -> Bool {
        cases.contains { $0.receiptNumber == receipt }
    }

    /// Looks the case up first so only real, reachable cases are saved.
    @MainActor
    func add(receipt: String, nickname: String) async throws {
        let snapshot = try await service.lookup(receipt)
        let tracked = TrackedCase(receiptNumber: receipt, nickname: nickname, snapshot: snapshot,
                                  lastError: nil, addedAt: Date())
        cases.removeAll { $0.receiptNumber == receipt }
        cases.insert(tracked, at: 0)
        save()
    }

    @MainActor
    func refresh(_ receipt: String) async {
        guard !refreshing.contains(receipt) else { return }
        refreshing.insert(receipt)
        defer { refreshing.remove(receipt) }
        do {
            let snapshot = try await service.lookup(receipt)
            update(receipt) { $0.snapshot = snapshot; $0.lastError = nil }
        } catch {
            update(receipt) { $0.lastError = error.localizedDescription }
        }
    }

    @MainActor
    func refreshAll() async {
        await withTaskGroup(of: Void.self) { group in
            for c in cases {
                group.addTask { await self.refresh(c.receiptNumber) }
            }
        }
    }

    func rename(_ receipt: String, to name: String) {
        update(receipt) { $0.nickname = name }
    }

    func remove(_ receipt: String) {
        cases.removeAll { $0.receiptNumber == receipt }
        save()
    }

    func remove(atOffsets offsets: IndexSet) {
        cases.remove(atOffsets: offsets)
        save()
    }

    private func update(_ receipt: String, _ change: (inout TrackedCase) -> Void) {
        guard let i = cases.firstIndex(where: { $0.receiptNumber == receipt }) else { return }
        change(&cases[i])
        save()
    }
}
