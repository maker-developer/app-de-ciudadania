import SwiftUI

struct SettingsView: View {
    @Environment(StudyStore.self) private var study
    @Environment(\.dismiss) private var dismiss
    @State private var confirmReset = false

    private var localQuestions: [CivicsQuestion] {
        CivicsBank.all.filter(\.isLocal)
    }

    var body: some View {
        @Bindable var study = study
        NavigationStack {
            Form {
                Section {
                    Toggle(isOn: $study.seniorMode) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Regla 65/20")
                            Text("Tengo 65 años o más y 20 años o más como residente permanente")
                                .font(.caption).foregroundStyle(.secondary)
                        }
                    }
                } footer: {
                    Text("Si calificas, solo estudias 20 preguntas y en la entrevista te harán 10; necesitas 6 correctas.")
                }

                Section("Estudio") {
                    Toggle("Mostrar traducción al español", isOn: $study.showSpanish)
                    Toggle("Leer la pregunta en voz alta al estudiar", isOn: $study.autoSpeak)
                }

                Section {
                    ForEach(localQuestions) { q in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(q.questionEs).font(.subheadline)
                            TextField("Tu respuesta", text: Binding(
                                get: { study.localAnswers[q.number] ?? "" },
                                set: { study.localAnswers[q.number] = $0 }
                            ))
                            .textFieldStyle(.roundedBorder)
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Mis respuestas locales")
                } footer: {
                    Text("Estas respuestas dependen de dónde vives. Puedes encontrarlas en senate.gov, house.gov y usa.gov.")
                }

                Section {
                    Button("Borrar mi progreso", role: .destructive) { confirmReset = true }
                }

                Section {
                    LabeledContent("Juramento", value: Bundle.main.appVersion)
                } footer: {
                    Text("Esta app no está afiliada a USCIS ni al gobierno de los Estados Unidos.")
                }
            }
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { dismiss() }
                }
            }
            .confirmationDialog("¿Borrar todo tu progreso de estudio?", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("Borrar progreso", role: .destructive) { study.resetProgress() }
            }
        }
    }
}

extension Bundle {
    var appVersion: String {
        let v = infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let b = infoDictionary?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (\(b))"
    }
}
