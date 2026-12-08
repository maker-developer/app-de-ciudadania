import SwiftUI

struct StudyView: View {
    @Environment(StudyStore.self) private var study

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        StudySessionView(title: "Repaso inteligente", deck: study.smartDeck())
                    } label: {
                        BigRow(title: "Repaso inteligente",
                               subtitle: "10 preguntas elegidas según lo que más necesitas",
                               symbol: "sparkles", tint: .accentColor)
                    }
                }

                Section("Por tema") {
                    ForEach(CivicsSection.allCases) { section in
                        let stats = study.mastered(in: section)
                        if stats.total > 0 {
                            NavigationLink {
                                StudySessionView(title: section.title,
                                                 deck: study.smartDeck(section: section, size: 15))
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: section.symbol)
                                        .font(.title3)
                                        .frame(width: 40, height: 40)
                                        .foregroundStyle(.white)
                                        .background(Color.accentColor.gradient,
                                                    in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(section.title).font(.headline)
                                        ProgressView(value: Double(stats.done), total: Double(stats.total))
                                            .tint(.green)
                                        Text("\(stats.done) de \(stats.total) dominadas")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                }

                Section {
                    NavigationLink {
                        QuestionListView()
                    } label: {
                        Label("Ver todas las preguntas", systemImage: "list.number")
                    }
                } footer: {
                    Text(study.seniorMode
                         ? "Estás estudiando las 20 preguntas de la regla 65/20. Cámbialo en Ajustes."
                         : "Banco oficial de 128 preguntas de educación cívica de USCIS (versión 2025).")
                }
            }
            .navigationTitle("Estudiar")
        }
    }
}

struct BigRow: View {
    let title: String
    let subtitle: String
    let symbol: String
    let tint: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.title2)
                .frame(width: 48, height: 48)
                .foregroundStyle(.white)
                .background(tint.gradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}

struct QuestionListView: View {
    @Environment(StudyStore.self) private var study
    @State private var query = ""
    @State private var selected: CivicsQuestion?

    private var filtered: [CivicsQuestion] {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        guard !q.isEmpty else { return study.pool }
        return study.pool.filter {
            $0.question.lowercased().contains(q) || $0.questionEs.lowercased().contains(q)
                || $0.answers.contains { $0.lowercased().contains(q) } || "\($0.number)" == q
        }
    }

    var body: some View {
        List {
            ForEach(CivicsSection.allCases) { section in
                let items = filtered.filter { $0.section == section }
                if !items.isEmpty {
                    Section(section.title) {
                        ForEach(items) { q in
                            Button { selected = q } label: { row(q) }
                                .tint(.primary)
                        }
                    }
                }
            }
        }
        .searchable(text: $query, prompt: "Buscar pregunta o respuesta")
        .navigationTitle("Preguntas")
        .sheet(item: $selected) { q in
            QuestionDetailSheet(question: q)
        }
    }

    private func row(_ q: CivicsQuestion) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(q.number)")
                .font(.footnote.monospacedDigit().weight(.semibold))
                .foregroundStyle(.secondary)
                .frame(width: 30, alignment: .trailing)
            VStack(alignment: .leading, spacing: 3) {
                Text(q.question).font(.subheadline.weight(.medium))
                if study.showSpanish {
                    Text(q.questionEs).font(.caption).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 4)
            statusDot(q)
        }
    }

    @ViewBuilder
    private func statusDot(_ q: CivicsQuestion) -> some View {
        if study.isMastered(q) {
            Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
        } else if !study.isNew(q) {
            Image(systemName: "circle.lefthalf.filled").foregroundStyle(.orange)
        }
    }
}

struct QuestionDetailSheet: View {
    let question: CivicsQuestion
    @State private var revealed = true
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            QuestionCard(question: question, revealed: $revealed)
                .padding()
                .background(Color(.systemGroupedBackground))
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Listo") { dismiss() }
                    }
                }
        }
        .presentationDetents([.large])
    }
}
