import AppKit
import PDFKit

/// 画面上で動かせる署名。
/// PDFKit は draw(with:in:) で描いた見た目を PDF に保存しないため、
/// 保存するときに SignatureBurner がページの中身へ焼き込む（architecture.md「難しいところ」）。
final class SignatureAnnotation: PDFAnnotation {
    let image: NSImage
    let signatureID: UUID

    init(bounds: CGRect, image: NSImage, signatureID: UUID) {
        self.image = image
        self.signatureID = signatureID
        super.init(bounds: bounds, forType: .stamp, withProperties: nil)
        userName = AuthorName.current
        modificationDate = Date()
        setValue(UUID().uuidString, forAnnotationKey: .name)
    }

    required init?(coder: NSCoder) {
        return nil
    }

    var cgImage: CGImage? {
        image.cgImage(forProposedRect: nil, context: nil, hints: nil)
    }

    override func draw(with box: PDFDisplayBox, in context: CGContext) {
        // super は呼ばない（呼ぶと標準のスタンプの絵が描かれる）
        guard let cgImage else { return }
        context.saveGState()
        context.interpolationQuality = .high
        context.draw(cgImage, in: bounds)
        context.restoreGState()
    }
}
