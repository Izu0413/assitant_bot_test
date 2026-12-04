import CoreGraphics
import Foundation
import PDFKit

/// 保存用の PDF データを作る。署名（SignatureAnnotation）はページの中身に焼き込み、
/// ハイライトなどほかの注釈は、あとから編集できる注釈のまま残す。
/// 表示中の文書（live）は変更しない：保存のあとも署名を動かせる。
enum SignatureBurner {
    struct Placed {
        let pageIndex: Int
        let bounds: CGRect
        let image: CGImage
    }

    static func flattenedData(of document: PDFDocument) -> Data? {
        var placed: [Placed] = []
        var detached: [(SignatureAnnotation, PDFPage)] = []

        for index in 0..<document.pageCount {
            guard let page = document.page(at: index) else { continue }
            for case let signature as SignatureAnnotation in page.annotations {
                if let image = signature.cgImage {
                    placed.append(Placed(pageIndex: index, bounds: signature.bounds, image: image))
                }
                detached.append((signature, page))
            }
        }

        // 署名を一時的に外して書き出す（外さないと、絵のない空のスタンプ注釈として保存されてしまう）
        for (signature, page) in detached {
            page.removeAnnotation(signature)
        }
        let data = document.dataRepresentation()
        for (signature, page) in detached {
            page.addAnnotation(signature)
        }

        guard let data else { return nil }
        if placed.isEmpty { return data }

        guard let copy = PDFDocument(data: data) else { return nil }
        let byPage = Dictionary(grouping: placed, by: \.pageIndex)
        for (index, items) in byPage.sorted(by: { $0.key < $1.key }) {
            guard let page = copy.page(at: index),
                  let burned = burn(items, into: page) else { return nil }
            copy.removePage(at: index)
            copy.insert(burned, at: index)
        }
        return copy.dataRepresentation()
    }

    /// ページの中身をそのまま描き、その上に署名の画像を描いた新しいページを作る。
    /// 文字や図形はベクターのまま残る。注釈は新しいページへ移す
    static func burn(_ items: [Placed], into page: PDFPage) -> PDFPage? {
        guard let source = page.pageRef else { return nil }
        var mediaBox = page.bounds(for: .mediaBox)
        let output = NSMutableData()
        guard let consumer = CGDataConsumer(data: output as CFMutableData),
              let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil) else { return nil }

        context.beginPDFPage(nil)
        // drawPDFPage はページの /Rotate を無視して中身だけを描く。注釈の座標と同じ座標系になる
        context.drawPDFPage(source)
        for item in items {
            context.interpolationQuality = .high
            context.draw(item.image, in: item.bounds)
        }
        context.endPDFPage()
        context.closePDF()

        guard let rendered = PDFDocument(data: output as Data),
              let newPage = rendered.page(at: 0) else { return nil }
        newPage.setBounds(page.bounds(for: .cropBox), for: .cropBox)
        newPage.rotation = page.rotation

        // ハイライトやリンクなどの注釈は、編集できる状態のまま移す。
        // 注意：フォームの入力欄（ウィジェット）を移した場合の互換性は未検証（build-log.md）
        let annotations = page.annotations
        for annotation in annotations {
            page.removeAnnotation(annotation)
            newPage.addAnnotation(annotation)
        }
        return newPage
    }
}
