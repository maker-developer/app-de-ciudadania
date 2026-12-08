import SwiftUI

struct AddCaseView: View {
    @Environment(CaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var receipt = ""
    @State private var nickname = ""
    @State private var loading = false
    @State private var error: String?
    @FocusState private var focused: Bool

    private var normalized: String { ReceiptNumber.normalize(receipt) }
    private var valid: Bool { ReceiptNumber.isValid(normalized) }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("IOE0123456789", text: $receipt)
                        .font(.title3.monospaced())
                        .textInputAutocapitalization(.characters)
                        .autocorrectionDisabled()
                        .focused($focused)
                        .onChange(of: receipt) { _, new in
                            let n = ReceiptNumber.normalize(new)
                            if n != new { receipt = n }
                            error = nil
                        }
                } header: {
                    Text("Número de recibo")
                } footer: {
                    Text("Son 3 letras y 10 números. Lo encuentras en la parte superior de tu notificación de USCIS (Formulario I-797).")
                }

                Section("Nombre (opcional)") {
                    TextField("Ej.: Mi naturalización", text: $nickname)
                }

                if let error {
                    Section {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                    }
                }

                Section {
                    Button {
                        Task { await submit() }
                    } label: {
                        HStack {
                            Spacer()
                            if loading { ProgressView() } else { Text("Consultar y guardar").bold() }
                            Spacer()
                        }
                    }
                    .disabled(!valid || loading)
                }
            }
            .navigationTitle("Agregar caso")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .onAppear { focused = true }
        }
    }

    private func submit() async {
        guard valid else { return }
        loading = true
        defer { loading = false }
        do {
            try await store.add(receipt: normalized, nickname: nickname.trimmingCharacters(in: .whitespaces))
            dismiss()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
