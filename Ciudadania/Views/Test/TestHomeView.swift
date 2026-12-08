import SwiftUI

struct TestHomeView: View {
    @Environment(StudyStore.self) private var study
    @State private var running: TestDeck?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    hero
                    howItWorks
                    if !study.testHistory.isEmpty { history }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Simulacro")
            .fullScreenCover(item: $running) { deck in
                TestSessionView(deck: deck.questions, rules: study.rules)
            }
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: "person.wave.2.fill")
                .font(.largeTitle)
            Text("Practica como en la entrevista")
                .font(.title2.bold())
            Text("El oficial te hará hasta \(study.rules.asked) preguntas en inglés. Necesitas \(study.rules.toPass) correctas para aprobar.")
                .foregroundStyle(.white.opacity(0.85))
            Button {
                running = TestDeck(study.testDeck())
            } label: {
                Text("Comenzar simulacro")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .foregroundStyle(Theme.navy)
                    .background(.white, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding(.top, 4)
        }
        .foregroundStyle(.white)
        .padding(22)
        .background(Theme.heroGradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Cómo funciona").font(.headline)
            step("1", "Escucha o lee la pregunta y responde en voz alta, en inglés.")
            step("2", "Toca «Ver respuesta» y compara con las respuestas oficiales.")
            step("3", "Sé honesto: marca si la respondiste bien.")
            step("4", "El simulacro termina cuando apruebas o ya no es posible aprobar, igual que en la entrevista real.")
        }
        .card()
    }

    private func step(_ n: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(n)
                .font(.subheadline.bold())
                .frame(width: 26, height: 26)
                .background(Color.accentColor.opacity(0.15), in: Circle())
                .foregroundStyle(Color.accentColor)
            Text(text).font(.subheadline)
        }
    }

    private var history: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tus simulacros").font(.headline)
            ForEach(study.testHistory.prefix(8)) { result in
                HStack {
                    Image(systemName: result.passed ? "checkmark.seal.fill" : "xmark.seal.fill")
                        .foregroundStyle(result.passed ? .green : Theme.flagRed)
                    VStack(alignment: .leading) {
                        Text(result.passed ? "Aprobado" : "No aprobado").font(.subheadline.weight(.semibold))
                        Text(result.date.formatted(.dateTime.day().month().hour().minute().locale(Locale(identifier: "es"))))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(result.correct) / \(result.correct + result.wrong)")
                        .font(.subheadline.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
        }
        .card()
    }
}

private struct TestDeck: Identifiable {
    let id = UUID()
    let questions: [CivicsQuestion]
    init(_ questions: [CivicsQuestion]) { self.questions = questions }
}
