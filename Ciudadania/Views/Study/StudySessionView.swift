import SwiftUI

/// Flashcard session: reveal the answer, then say whether you knew it.
struct StudySessionView: View {
    @Environment(StudyStore.self) private var study
    @Environment(\.dismiss) private var dismiss

    let title: String
    @State private var deck: [CivicsQuestion]
    @State private var index = 0
    @State private var revealed = false
    @State private var knew = 0
    @State private var feedback = 0

    init(title: String, deck: [CivicsQuestion]) {
        self.title = title
        _deck = State(initialValue: deck)
    }

    private var finished: Bool { index >= deck.count }

    var body: some View {
        VStack(spacing: 20) {
            if finished {
                summary
            } else {
                ProgressView(value: Double(index), total: Double(deck.count))
                    .tint(.accentColor)
                QuestionCard(question: deck[index], revealed: $revealed)
                    .id(deck[index].id)
                    .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)))
                controls
            }
        }
        .padding()
        .background(Color(.systemGroupedBackground))
        .navigationTitle(finished ? "" : "\(index + 1) de \(deck.count)")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: feedback)
        .onAppear(perform: autoSpeak)
        .onDisappear { Speaker.shared.stop() }
    }

    @ViewBuilder
    private var controls: some View {
        if revealed {
            HStack(spacing: 12) {
                Button { answer(false) } label: {
                    Label("Repasar", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(PrimaryButtonStyle(tint: Theme.flagRed))
                Button { answer(true) } label: {
                    Label("Me la sé", systemImage: "checkmark")
                }
                .buttonStyle(PrimaryButtonStyle(tint: .green))
            }
        } else {
            Button { revealed = true } label: {
                Text("Ver respuesta")
            }
            .buttonStyle(PrimaryButtonStyle())
        }
    }

    private var summary: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: knew == deck.count ? "star.circle.fill" : "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(knew == deck.count ? Theme.gold : .green)
                .symbolEffect(.bounce, value: finished)
            Text("¡Sesión completada!")
                .font(.title.bold())
            Text("Te supiste \(knew) de \(deck.count) preguntas.")
                .font(.title3)
                .foregroundStyle(.secondary)
            Text("Las que marcaste para repasar volverán a aparecer pronto.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Spacer()
            Button("Otra sesión") {
                withAnimation {
                    deck = study.smartDeck(size: deck.count)
                    index = 0; knew = 0; revealed = false
                }
                autoSpeak()
            }
            .buttonStyle(PrimaryButtonStyle())
            Button("Terminar") { dismiss() }
                .font(.headline)
                .padding(.bottom)
        }
    }

    private func answer(_ knewIt: Bool) {
        study.record(deck[index], knewIt: knewIt)
        if knewIt { knew += 1; feedback += 1 }
        revealed = false
        withAnimation(.spring(duration: 0.4)) { index += 1 }
        autoSpeak()
    }

    private func autoSpeak() {
        guard study.autoSpeak, index < deck.count else { return }
        Speaker.shared.speak(deck[index].question)
    }
}
