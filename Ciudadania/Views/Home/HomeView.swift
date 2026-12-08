import SwiftUI

struct HomeView: View {
    @Environment(StudyStore.self) private var study
    @Environment(CaseStore.self) private var cases
    @Binding var selectedTab: AppTab
    @State private var showingSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    hero
                    stats
                    actions
                    caseSummary
                    sourceNote
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Hola 👋")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingSettings = true } label: { Image(systemName: "gearshape") }
                        .accessibilityLabel("Ajustes")
                }
            }
            .sheet(isPresented: $showingSettings) { SettingsView() }
        }
    }

    private var hero: some View {
        HStack(spacing: 20) {
            ZStack {
                ProgressRing(progress: study.progress, lineWidth: 11, tint: .white)
                VStack(spacing: 0) {
                    Text("\(Int((study.progress * 100).rounded()))%")
                        .font(.title2.bold().monospacedDigit())
                    Text("listo").font(.caption2).opacity(0.8)
                }
            }
            .frame(width: 96, height: 96)

            VStack(alignment: .leading, spacing: 6) {
                Text("Tu camino a la ciudadanía")
                    .font(.headline)
                Text("Dominas \(study.masteredCount) de \(study.pool.count) preguntas\(study.seniorMode ? " (65/20)" : "").")
                    .font(.subheadline)
                    .opacity(0.85)
                Text(encouragement)
                    .font(.footnote)
                    .opacity(0.75)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(20)
        .background(Theme.heroGradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var encouragement: String {
        switch study.progress {
        case 0: "Empieza hoy con 10 preguntas."
        case ..<0.3: "¡Buen comienzo! La constancia es la clave."
        case ..<0.7: "Vas muy bien. Sigue así."
        case ..<1: "¡Ya casi! Practica el simulacro."
        default: "¡Lo dominas todo! Mantén el repaso."
        }
    }

    private var stats: some View {
        HStack(spacing: 12) {
            stat(study.masteredCount, "Dominadas", .green, "checkmark.seal.fill")
            stat(study.learningCount, "Aprendiendo", .orange, "circle.lefthalf.filled")
            stat(study.newCount, "Nuevas", .accentColor, "sparkle")
        }
    }

    private func stat(_ value: Int, _ label: String, _ tint: Color, _ symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol).foregroundStyle(tint)
            Text("\(value)").font(.title2.bold().monospacedDigit())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .card(padding: 14)
    }

    private var actions: some View {
        VStack(spacing: 0) {
            NavigationLink {
                StudySessionView(title: "Repaso inteligente", deck: study.smartDeck())
            } label: {
                actionRow("Continuar estudiando", "10 tarjetas según tu progreso", "rectangle.stack.fill", .accentColor)
            }
            Divider().padding(.leading, 70)
            Button { selectedTab = .test } label: {
                actionRow("Simulacro de entrevista", "\(study.rules.asked) preguntas, como el día de la cita", "checkmark.seal.fill", Theme.flagRed)
            }
        }
        .buttonStyle(.plain)
        .card(padding: 4)
    }

    private func actionRow(_ title: String, _ subtitle: String, _ symbol: String, _ tint: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: symbol)
                .font(.title3)
                .frame(width: 44, height: 44)
                .foregroundStyle(.white)
                .background(tint.gradient, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(.tertiary)
        }
        .padding(12)
        .contentShape(Rectangle())
    }

    private var caseSummary: some View {
        Button { selectedTab = .cases } label: {
            HStack(spacing: 14) {
                let first = cases.cases.first
                let tone = first?.snapshot?.tone ?? .neutral
                Image(systemName: first == nil ? "doc.text.magnifyingglass" : tone.symbol)
                    .font(.title2)
                    .foregroundStyle(first == nil ? Color.accentColor : tone.color)
                    .frame(width: 44)
                VStack(alignment: .leading, spacing: 2) {
                    Text(first == nil ? "Consulta tu caso de USCIS" : first!.displayName)
                        .font(.headline)
                    Text(first?.snapshot?.title ?? "Agrega tu número de recibo para seguirlo")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.footnote.bold()).foregroundStyle(.tertiary)
            }
            .card()
        }
        .buttonStyle(.plain)
    }

    private var sourceNote: some View {
        Link(destination: CivicsBank.sourceURL) {
            Label("Preguntas oficiales de USCIS, versión 2025", systemImage: "checkmark.shield")
                .font(.footnote)
        }
        .padding(.top, 4)
    }
}
