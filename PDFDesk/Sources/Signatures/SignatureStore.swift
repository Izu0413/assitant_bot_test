import AppKit
import Foundation

struct SavedSignature: Identifiable, Hashable {
    let id: UUID
    let url: URL
    let image: NSImage
    let createdAt: Date

    var aspectRatio: CGFloat {
        let size = image.size
        return size.height > 0 ? size.width / size.height : 3
    }
}

/// 保存した署名の置き場所。
/// 試作では アプリのコンテナ内（サンドボックスで守られる Application Support）に PNG で置く。
/// architecture.md ではキーチェーンに暗号化して置く設計なので、必須機能のマイルストーンで移す（build-log.md）
final class SignatureStore: ObservableObject {
    static let shared = SignatureStore()

    @Published private(set) var items: [SavedSignature] = []

    private let directory: URL

    init(directory: URL? = nil) {
        if let directory {
            self.directory = directory
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            self.directory = base.appendingPathComponent("PDFDesk/Signatures", isDirectory: true)
        }
        reload()
    }

    func reload() {
        let fm = FileManager.default
        try? fm.createDirectory(at: directory, withIntermediateDirectories: true)
        let urls = (try? fm.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.creationDateKey])) ?? []
        items = urls
            .filter { $0.pathExtension.lowercased() == "png" }
            .compactMap { url -> SavedSignature? in
                guard let id = UUID(uuidString: url.deletingPathExtension().lastPathComponent),
                      let image = NSImage(contentsOf: url) else { return nil }
                let created = (try? url.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast
                return SavedSignature(id: id, url: url, image: image, createdAt: created)
            }
            .sorted { $0.createdAt < $1.createdAt }
    }

    func add(pngData: Data) throws -> SavedSignature {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let id = UUID()
        let url = directory.appendingPathComponent(id.uuidString).appendingPathExtension("png")
        try pngData.write(to: url, options: .atomic)
        guard let image = NSImage(data: pngData) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let signature = SavedSignature(id: id, url: url, image: image, createdAt: Date())
        items.append(signature)
        return signature
    }

    func delete(_ signature: SavedSignature) {
        try? FileManager.default.removeItem(at: signature.url)
        items.removeAll { $0.id == signature.id }
    }
}
