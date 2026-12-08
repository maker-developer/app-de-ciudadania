import SwiftUI

struct CasesView: View {
    @Environment(CaseStore.self) private var store
    @State private var showingAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if store.cases.isEmpty {
                    empty
                } else {
                    list
                }
            }
            .navigationTitle("Mis casos")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingAdd = true } label: { Image(systemName: "plus") }
                        .accessibilityLabel("Agregar caso")
                }
            }
            .sheet(isPresented: $showingAdd) { AddCaseView() }
        }
    }

    private var list: some View {
        List {
            ForEach(store.cases) { tracked in
                NavigationLink(value: tracked.receiptNumber) {
                    CaseRow(tracked: tracked, loading: store.refreshing.contains(tracked.receiptNumber))
                }
            }
            .onDelete { store.remove(atOffsets: $0) }

            Section {
            } footer: {
                Text("Desliza hacia abajo para actualizar. La información proviene de USCIS; ante cualquier duda, confírmala en uscis.gov.")
            }
        }
        .refreshable { await store.refreshAll() }
        .navigationDestination(for: String.self) { receipt in
            CaseDetailView(receipt: receipt)
        }
    }

    private var empty: some View {
        ContentUnavailableView {
            Label("Sigue tus casos de USCIS", systemImage: "doc.text.magnifyingglass")
        } description: {
            Text("Agrega tu número de recibo (por ejemplo, IOE0123456789) y consulta el estado de tu caso cuando quieras.")
        } actions: {
            Button("Agregar caso") { showingAdd = true }
                .buttonStyle(.borderedProminent)
            Button("Probar con un caso de demostración") {
                Task { try? await store.add(receipt: ReceiptNumber.demo, nickname: "Caso de prueba") }
            }
        }
    }
}

struct CaseRow: View {
    let tracked: TrackedCase
    let loading: Bool

    var body: some View {
        HStack(spacing: 14) {
            let tone = tracked.snapshot?.tone ?? .neutral
            Image(systemName: tone.symbol)
                .font(.title2)
                .foregroundStyle(tone.color)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 3) {
                Text(tracked.displayName).font(.headline)
                Text(tracked.snapshot?.title ?? "Sin consultar")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                Text(tracked.receiptNumber)
                    .font(.caption.monospaced())
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            if loading { ProgressView() }
            else if tracked.lastError != nil {
                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
            }
        }
        .padding(.vertical, 4)
    }
}
