import SwiftUI

struct CaseDetailView: View {
    @Environment(CaseStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let receipt: String

    @State private var renaming = false
    @State private var newName = ""
    @State private var confirmDelete = false

    private var tracked: TrackedCase? { store.cases.first { $0.receiptNumber == receipt } }

    var body: some View {
        ScrollView {
            if let tracked {
                VStack(alignment: .leading, spacing: 16) {
                    statusCard(tracked)
                    if let error = tracked.lastError {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.orange)
                            .card()
                    }
                    if let snap = tracked.snapshot {
                        details(snap)
                        if !snap.history.isEmpty { history(snap) }
                    }
                    Link(destination: URL(string: "https://egov.uscis.gov/")!) {
                        Label("Ver en el sitio de USCIS", systemImage: "safari")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 4)
                }
                .padding()
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(tracked?.displayName ?? "Caso")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await store.refresh(receipt) }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { Task { await store.refresh(receipt) } } label: {
                        Label("Actualizar", systemImage: "arrow.clockwise")
                    }
                    Button {
                        newName = tracked?.nickname ?? ""
                        renaming = true
                    } label: { Label("Cambiar nombre", systemImage: "pencil") }
                    Button {
                        UIPasteboard.general.string = receipt
                    } label: { Label("Copiar número de recibo", systemImage: "doc.on.doc") }
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label("Eliminar", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .alert("Nombre del caso", isPresented: $renaming) {
            TextField("Nombre", text: $newName)
            Button("Guardar") { store.rename(receipt, to: newName.trimmingCharacters(in: .whitespaces)) }
            Button("Cancelar", role: .cancel) {}
        }
        .confirmationDialog("¿Eliminar este caso de la app?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Eliminar", role: .destructive) {
                store.remove(receipt)
                dismiss()
            }
        } message: {
            Text("Solo se borra de este iPhone. Tu caso en USCIS no cambia.")
        }
    }

    private func statusCard(_ tracked: TrackedCase) -> some View {
        let tone = tracked.snapshot?.tone ?? .neutral
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: tone.symbol).font(.title)
                Spacer()
                if store.refreshing.contains(receipt) { ProgressView().tint(.white) }
                if tracked.snapshot?.isDemo == true {
                    Text("DEMO").font(.caption.bold())
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(.white.opacity(0.25), in: Capsule())
                }
            }
            Text(tracked.snapshot?.title ?? "Sin información todavía")
                .font(.title2.bold())
            if let detail = tracked.snapshot?.detail {
                Text(detail).font(.callout).foregroundStyle(.white.opacity(0.9))
            }
            if let fetched = tracked.snapshot?.fetchedAt {
                Text("Consultado \(fetched.formatted(.relative(presentation: .named).locale(Locale(identifier: "es"))))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tone.color.gradient, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func details(_ snap: CaseSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            row("Número de recibo", snap.receiptNumber, mono: true)
            if let form = snap.formType { Divider(); row("Formulario", form) }
            if let s = CaseDates.display(snap.submittedDate) { Divider(); row("Presentado", s) }
            if let m = CaseDates.display(snap.modifiedDate) { Divider(); row("Última actualización", m) }
        }
        .card()
    }

    private func row(_ label: String, _ value: String, mono: Bool = false) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(mono ? .body.monospaced() : .body)
                .multilineTextAlignment(.trailing)
                .textSelection(.enabled)
        }
        .font(.subheadline)
    }

    private func history(_ snap: CaseSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Historial").font(.headline)
            ForEach(Array(snap.history.enumerated()), id: \.offset) { i, entry in
                HStack(alignment: .top, spacing: 12) {
                    VStack(spacing: 0) {
                        Circle().fill(i == 0 ? Color.accentColor : Color.secondary.opacity(0.4))
                            .frame(width: 10, height: 10)
                            .padding(.top, 5)
                        if i < snap.history.count - 1 {
                            Rectangle().fill(Color.secondary.opacity(0.25)).frame(width: 2)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.textEs ?? entry.textEn ?? "Actualización")
                            .font(.subheadline.weight(.medium))
                        if let d = CaseDates.display(entry.date) {
                            Text(d).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    .padding(.bottom, 6)
                }
            }
        }
        .card()
    }
}
