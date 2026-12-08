import SwiftUI

/// Front: the question in English (as the officer asks it). Back: the accepted answers.
struct QuestionCard: View {
    @Environment(StudyStore.self) private var study
    let question: CivicsQuestion
    @Binding var revealed: Bool

    var body: some View {
        ZStack {
            front
                .opacity(revealed ? 0 : 1)
                .rotation3DEffect(.degrees(revealed ? 180 : 0), axis: (x: 0, y: 1, z: 0))
            back
                .opacity(revealed ? 1 : 0)
                .rotation3DEffect(.degrees(revealed ? 0 : -180), axis: (x: 0, y: 1, z: 0))
        }
        .animation(.spring(duration: 0.5, bounce: 0.2), value: revealed)
        .onTapGesture { revealed.toggle() }
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(revealed ? "Toca para ver la pregunta" : "Toca para ver la respuesta")
    }

    private var header: some View {
        HStack {
            Chip(text: question.section.title, symbol: question.section.symbol)
            if question.is6520 { Chip(text: "65/20", symbol: "star.fill", tint: Theme.gold) }
            Spacer()
            Text("#\(question.number)")
                .font(.subheadline.monospacedDigit().weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }

    private var front: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            Spacer(minLength: 0)
            Text(question.question)
                .font(.title2.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)
            if study.showSpanish {
                Text(question.questionEs)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            HStack {
                Button {
                    Speaker.shared.speak(question.question)
                } label: {
                    Label("Escuchar", systemImage: "speaker.wave.2.fill")
                        .font(.subheadline.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .clipShape(Capsule())
                Spacer()
                Label("Toca para ver la respuesta", systemImage: "hand.tap")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: .black.opacity(0.08), radius: 16, y: 8)
    }

    private var back: some View {
        VStack(alignment: .leading, spacing: 14) {
            header
            Text(question.question)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    answersSection
                    if let exp = question.explanationEs {
                        Label {
                            Text(exp)
                        } icon: {
                            Image(systemName: "lightbulb.fill").foregroundStyle(Theme.gold)
                        }
                        .font(.callout)
                    }
                    if let note = question.note {
                        Text(note).font(.footnote).foregroundStyle(.secondary)
                    }
                    if question.changesOverTime && !question.isLocal {
                        Label("Esta respuesta puede cambiar. Verifícala en uscis.gov antes de tu entrevista.",
                              systemImage: "clock.arrow.circlepath")
                            .font(.footnote)
                            .foregroundStyle(.orange)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous)
            .strokeBorder(Color.accentColor.opacity(0.35), lineWidth: 2))
        .shadow(color: .black.opacity(0.08), radius: 16, y: 8)
    }

    @ViewBuilder
    private var answersSection: some View {
        let answers = study.answers(for: question)
        if question.isLocal && answers.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                Text("La respuesta depende de dónde vives.")
                    .font(.headline)
                Text("Escríbela en Ajustes → Mis respuestas locales para practicarla aquí.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        } else {
            if question.answers.count > 1 || question.isLocal {
                Text(question.isLocal ? "Tu respuesta" : "Cualquiera de estas respuestas es válida")
                    .font(.caption.weight(.semibold))
                    .textCase(.uppercase)
                    .foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 10) {
                ForEach(answers, id: \.self) { answer in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                        Text(answer).font(.title3.weight(.semibold))
                        Spacer(minLength: 0)
                        Button {
                            Speaker.shared.speak(answer)
                        } label: {
                            Image(systemName: "speaker.wave.2")
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Escuchar respuesta")
                    }
                }
            }
        }
    }
}
