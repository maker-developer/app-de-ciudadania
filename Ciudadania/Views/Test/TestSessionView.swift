import SwiftUI

struct TestSessionView: View {
    @Environment(StudyStore.self) private var study
    @Environment(\.dismiss) private var dismiss

    let deck: [CivicsQuestion]
    let rules: TestRules

    @State private var index = 0
    @State private var revealed = false
    @State private var correct = 0
    @State private var wrong = 0
    @State private var done = false
    @State private var confirmExit = false

    private var passed: Bool { correct >= rules.toPass }

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                if done {
                    result
                } else {
                    scoreboard
                    QuestionCard(question: deck[index], revealed: $revealed)
                        .id(deck[index].id)
                        .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                                removal: .move(edge: .leading).combined(with: .opacity)))
                    controls
                }
            }
            .padding()
            .background(Color(.systemGroupedBackground))
            .navigationTitle(done ? "" : "Pregunta \(index + 1)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !done {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Salir") { confirmExit = true }
                    }
                }
            }
            .confirmationDialog("¿Salir del simulacro?", isPresented: $confirmExit, titleVisibility: .visible) {
                Button("Salir sin guardar", role: .destructive) { dismiss() }
            }
            .sensoryFeedback(.success, trigger: correct)
            .sensoryFeedback(.error, trigger: wrong)
            .onAppear { speakCurrent() }
            .onDisappear { Speaker.shared.stop() }
        }
    }

    private var scoreboard: some View {
        HStack(spacing: 12) {
            scoreTile(value: correct, label: "Correctas", goal: rules.toPass, tint: .green)
            scoreTile(value: wrong, label: "Incorrectas", goal: rules.maxWrong, tint: Theme.flagRed)
        }
    }

    private func scoreTile(value: Int, label: String, goal: Int, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(value)").font(.title.bold().monospacedDigit()).foregroundStyle(tint)
                Text("/ \(goal)").font(.subheadline).foregroundStyle(.secondary)
            }
            Text(label).font(.caption).foregroundStyle(.secondary)
            ProgressView(value: Double(value), total: Double(goal)).tint(tint)
        }
        .card(padding: 12)
    }

    @ViewBuilder
    private var controls: some View {
        if revealed {
            HStack(spacing: 12) {
                Button { grade(false) } label: { Label("Fallé", systemImage: "xmark") }
                    .buttonStyle(PrimaryButtonStyle(tint: Theme.flagRed))
                Button { grade(true) } label: { Label("Correcta", systemImage: "checkmark") }
                    .buttonStyle(PrimaryButtonStyle(tint: .green))
            }
        } else {
            Button("Ver respuesta") { revealed = true }
                .buttonStyle(PrimaryButtonStyle())
        }
    }

    private var result: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: passed ? "checkmark.seal.fill" : "arrow.clockwise.circle.fill")
                .font(.system(size: 90))
                .foregroundStyle(passed ? .green : .orange)
                .symbolEffect(.bounce, value: done)
            Text(passed ? "¡Aprobaste!" : "Esta vez no")
                .font(.largeTitle.bold())
            Text("\(correct) correctas de \(correct + wrong) preguntas")
                .font(.title3)
                .foregroundStyle(.secondary)
            Text(passed
                 ? "Así se hace. Sigue practicando para llegar con total confianza."
                 : "Necesitabas \(rules.toPass) correctas. Repasa las que fallaste y vuelve a intentarlo.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Spacer()
            Button("Terminar") { dismiss() }
                .buttonStyle(PrimaryButtonStyle())
        }
    }

    private func grade(_ isCorrect: Bool) {
        study.record(deck[index], knewIt: isCorrect)
        if isCorrect { correct += 1 } else { wrong += 1 }
        revealed = false

        let outOfQuestions = index + 1 >= deck.count
        if correct >= rules.toPass || wrong >= rules.maxWrong || outOfQuestions {
            study.recordTest(correct: correct, wrong: wrong, passed: correct >= rules.toPass)
            Speaker.shared.stop()
            withAnimation(.spring) { done = true }
        } else {
            withAnimation(.spring(duration: 0.4)) { index += 1 }
            speakCurrent()
        }
    }

    private func speakCurrent() {
        guard !done, index < deck.count else { return }
        Speaker.shared.speak(deck[index].question)
    }
}
