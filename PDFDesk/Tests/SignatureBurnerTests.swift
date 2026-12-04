import AppKit
import PDFKit
import XCTest
@testable import PDFDesk

final class SignatureBurnerTests: XCTestCase {
    /// 文字が1行あるだけの1ページの PDF を作る
    private func makeDocument() throws -> PDFDocument {
        var box = CGRect(x: 0, y: 0, width: 595, height: 842)
        let data = NSMutableData()
        let consumer = try XCTUnwrap(CGDataConsumer(data: data as CFMutableData))
        let context = try XCTUnwrap(CGContext(consumer: consumer, mediaBox: &box, nil))
        context.beginPDFPage(nil)
        let graphics = NSGraphicsContext(cgContext: context, flipped: false)
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = graphics
        ("支払期日は請求書発行日から30日以内とする。" as NSString)
            .draw(at: CGPoint(x: 72, y: 760), withAttributes: [.font: NSFont.systemFont(ofSize: 14)])
        NSGraphicsContext.restoreGraphicsState()
        context.endPDFPage()
        context.closePDF()
        return try XCTUnwrap(PDFDocument(data: data as Data))
    }

    private func makeSignatureImage() -> NSImage {
        NSImage(size: NSSize(width: 300, height: 100), flipped: false) { rect in
            NSColor.black.setStroke()
            let path = NSBezierPath()
            path.move(to: CGPoint(x: 10, y: 20))
            path.line(to: CGPoint(x: rect.maxX - 10, y: rect.maxY - 20))
            path.lineWidth = 6
            path.stroke()
            return true
        }
    }

    func testSignatureIsBurnedInAndHighlightStaysEditable() throws {
        let document = try makeDocument()
        let page = try XCTUnwrap(document.page(at: 0))
        let highlight = try XCTUnwrap(AnnotationFactory.highlight(
            lineRects: [CGRect(x: 72, y: 758, width: 300, height: 18)],
            color: .yellow, author: "テスト", date: Date(), quotedText: nil))
        page.addAnnotation(highlight)
        let signature = SignatureAnnotation(bounds: CGRect(x: 72, y: 100, width: 150, height: 50),
                                            image: makeSignatureImage(), signatureID: UUID())
        page.addAnnotation(signature)

        let data = try XCTUnwrap(SignatureBurner.flattenedData(of: document))
        let saved = try XCTUnwrap(PDFDocument(data: data))
        let savedPage = try XCTUnwrap(saved.page(at: 0))

        XCTAssertEqual(saved.pageCount, 1)
        // 署名は注釈としては残らない（ページの中身になっている）
        XCTAssertFalse(savedPage.annotations.contains { $0.type == PDFAnnotationSubtype.stamp.rawValue })
        // ハイライトは注釈のまま残る
        XCTAssertEqual(savedPage.annotations.filter { $0.type == PDFAnnotationSubtype.highlight.rawValue }.count, 1)
        // 本文の文字は文字のまま残る（検索できる）
        XCTAssertTrue(savedPage.string?.contains("請求書") ?? false)
        // 署名のあった場所に黒い線が描かれている
        XCTAssertTrue(hasDarkPixels(in: savedPage, rect: CGRect(x: 72, y: 100, width: 150, height: 50)))

        // 表示中の文書は変わらない（保存後も署名を動かせる）
        XCTAssertTrue(page.annotations.contains { $0 === signature })
        XCTAssertTrue(page.annotations.contains { $0 === highlight })
    }

    func testDocumentWithoutSignaturesIsWrittenAsIs() throws {
        let document = try makeDocument()
        let data = try XCTUnwrap(SignatureBurner.flattenedData(of: document))
        let saved = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertEqual(saved.pageCount, document.pageCount)
        XCTAssertTrue(saved.page(at: 0)?.string?.contains("請求書") ?? false)
    }

    func testRotationAndCropBoxArePreserved() throws {
        let document = try makeDocument()
        let page = try XCTUnwrap(document.page(at: 0))
        page.rotation = 90
        let crop = CGRect(x: 20, y: 20, width: 500, height: 800)
        page.setBounds(crop, for: .cropBox)
        page.addAnnotation(SignatureAnnotation(bounds: CGRect(x: 100, y: 100, width: 120, height: 40),
                                               image: makeSignatureImage(), signatureID: UUID()))

        let saved = try XCTUnwrap(PDFDocument(data: try XCTUnwrap(SignatureBurner.flattenedData(of: document))))
        let savedPage = try XCTUnwrap(saved.page(at: 0))
        XCTAssertEqual(savedPage.rotation, 90)
        XCTAssertEqual(savedPage.bounds(for: .cropBox), crop)
    }

    /// ページの指定範囲（ページ座標）を画像にして、暗い画素があるかを見る
    private func hasDarkPixels(in page: PDFPage, rect: CGRect) -> Bool {
        let mediaBox = page.bounds(for: .mediaBox)
        let width = Int(mediaBox.width), height = Int(mediaBox.height)
        guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let cgPage = page.pageRef else { return false }
        context.setFillColor(NSColor.white.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.translateBy(x: -mediaBox.minX, y: -mediaBox.minY)
        context.drawPDFPage(cgPage)
        guard let image = context.makeImage(),
              let pixels = image.dataProvider?.data,
              let bytes = CFDataGetBytePtr(pixels) else { return false }
        let bytesPerRow = image.bytesPerRow
        for y in Int(rect.minY)..<Int(rect.maxY) {
            for x in Int(rect.minX)..<Int(rect.maxX) {
                // CGImage の行は上から順。ページ座標は下が 0
                let row = height - 1 - y
                let offset = row * bytesPerRow + x * 4
                if bytes[offset] < 80 && bytes[offset + 1] < 80 && bytes[offset + 2] < 80 {
                    return true
                }
            }
        }
        return false
    }
}
