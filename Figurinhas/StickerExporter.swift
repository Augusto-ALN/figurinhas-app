import UIKit

// Formato enviado ao WhatsApp pelo pasteboard, conforme o README oficial
// (github.com/WhatsApp/stickers, pasta iOS). Confirme o nome do tipo do
// pasteboard no README antes de publicar.
enum StickerExporter {
    static let pasteboardType = "net.whatsapp.third-party.sticker-pack"

    enum ExportError: LocalizedError {
        case missingResources(String)
        case tooFewStickers(String)
        case tooManyStickers(String)
        case whatsappNotAvailable

        var errorDescription: String? {
            switch self {
            case .missingResources(let p): return "Arquivos do pacote \(p) não encontrados."
            case .tooFewStickers(let p): return "O pacote \(p) precisa de pelo menos 3 figurinhas."
            case .tooManyStickers(let p): return "O pacote \(p) tem mais de 30 figurinhas."
            case .whatsappNotAvailable: return "WhatsApp não está instalado neste iPhone."
            }
        }
    }

    struct StickerJSON: Codable {
        let image_data: String
        let emojis: [String]
        let accessibility_text: String
    }

    struct PackJSON: Codable {
        let identifier: String
        let name: String
        let publisher: String
        let ios_app_store_link: String
        let android_play_store_link: String
        let tray_image: String
        let stickers: [StickerJSON]
    }

    static func sendToWhatsApp(pack: PackInfo) throws {
        guard let whatsappURL = URL(string: "whatsapp://stickerPack"),
              UIApplication.shared.canOpenURL(whatsappURL) else {
            throw ExportError.whatsappNotAvailable
        }

        let folder = try packFolder(pack.id)
        let webps = try FileManager.default
            .contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension.lowercased() == "webp" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }

        if webps.count < 3 { throw ExportError.tooFewStickers(pack.title) }
        if webps.count > 30 { throw ExportError.tooManyStickers(pack.title) }

        let trayURL = folder.appendingPathComponent("tray.png")
        guard let trayData = try? Data(contentsOf: trayURL) else {
            throw ExportError.missingResources(pack.title)
        }

        let stickers = try webps.map { url -> StickerJSON in
            let data = try Data(contentsOf: url)
            let name = url.deletingPathExtension().lastPathComponent
            return StickerJSON(
                image_data: data.base64EncodedString(),
                emojis: ["😀"],
                accessibility_text: name
            )
        }

        let payload = PackJSON(
            identifier: pack.id,
            name: pack.title,
            publisher: "Figurinhas",
            ios_app_store_link: "",
            android_play_store_link: "",
            tray_image: trayData.base64EncodedString(),
            stickers: stickers
        )

        let json = try JSONEncoder().encode(payload)
        UIPasteboard.general.setData(json, forPasteboardType: pasteboardType)
        UIApplication.shared.open(whatsappURL, options: [:], completionHandler: nil)
    }

    private static func packFolder(_ id: String) throws -> URL {
        guard let base = Bundle.main.resourceURL else {
            throw ExportError.missingResources(id)
        }
        let folder = base.appendingPathComponent(id, isDirectory: true)
        guard FileManager.default.fileExists(atPath: folder.path) else {
            throw ExportError.missingResources(id)
        }
        return folder
    }
}
