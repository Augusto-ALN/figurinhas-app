import SwiftUI

struct PackInfo: Identifiable {
    let id: String      // pasta dentro de Resources (pack1, pack2)
    let title: String   // nome mostrado no WhatsApp
}

struct ContentView: View {
    private let packs = [
        PackInfo(id: "pack1", title: "Figurinhas 1"),
        PackInfo(id: "pack2", title: "Figurinhas 2"),
    ]

    @State private var message: String?

    var body: some View {
        NavigationView {
            List(packs) { pack in
                Button("Adicionar \(pack.title) ao WhatsApp") {
                    do {
                        try StickerExporter.sendToWhatsApp(pack: pack)
                    } catch {
                        message = error.localizedDescription
                    }
                }
            }
            .navigationTitle("Figurinhas")
            .alert("Erro", isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(message ?? "")
            }
        }
    }
}
