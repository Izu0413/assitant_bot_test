import AppKit
import PDFKit

/// PDF の仕様に沿った注釈を作る。
/// 他の PDF ビューアでも表示されるよう、/NM（ID）・/T（作成者）・/M（更新日時）・/QuadPoints を必ず入れる。
enum AnnotationFactory {
    /// 選択範囲から、ページごとに1つのハイライト注釈を作る（複数行は1つの注釈に複数の四角形として持つ）
    static func highlights(for selection: PDFSelection, color: NSColor, author: String,
                           date: Date = Date()) -> [(PDFAnnotation, PDFPage)] {
        var rectsByPage: [ObjectIdentifier: (page: PDFPage, rects: [CGRect])] = [:]
        var order: [ObjectIdentifier] = []
        for line in selection.selectionsByLine() {
            for page in line.pages {
                let rect = line.bounds(for: page)
                guard rect.width > 0.5, rect.height > 0.5 else { continue }
                let key = ObjectIdentifier(page)
                if rectsByPage[key] == nil {
                    rectsByPage[key] = (page, [])
                    order.append(key)
                }
                rectsByPage[key]?.rects.append(rect)
            }
        }
        return order.compactMap { key in
            guard let entry = rectsByPage[key],
                  let annotation = highlight(lineRects: entry.rects, color: color, author: author,
                                             date: date, quotedText: nil) else { return nil }
            return (annotation, entry.page)
        }
    }

    /// 行ごとの四角形（ページ座標）から、ハイライト注釈を1つ作る
    static func highlight(lineRects: [CGRect], color: NSColor, author: String, date: Date,
                          quotedText: String?) -> PDFAnnotation? {
        guard let first = lineRects.first else { return nil }
        let union = lineRects.dropFirst().reduce(first) { $0.union($1) }
        let annotation = PDFAnnotation(bounds: union, forType: .highlight, withProperties: nil)
        annotation.color = color
        annotation.userName = author
        annotation.modificationDate = date
        annotation.setValue(UUID().uuidString, forAnnotationKey: .name)
        annotation.quadrilateralPoints = quadPoints(for: lineRects, relativeTo: union.origin)
        if let quotedText, !quotedText.isEmpty {
            annotation.contents = quotedText
        }
        return annotation
    }

    /// PDFKit の quadrilateralPoints は注釈の bounds の原点からの相対座標で、
    /// 1つの四角形につき 左上・右上・左下・右下 の順に4点
    static func quadPoints(for rects: [CGRect], relativeTo origin: CGPoint) -> [NSValue] {
        rects.flatMap { rect -> [NSValue] in
            let r = rect.offsetBy(dx: -origin.x, dy: -origin.y)
            return [
                NSValue(point: CGPoint(x: r.minX, y: r.maxY)),
                NSValue(point: CGPoint(x: r.maxX, y: r.maxY)),
                NSValue(point: CGPoint(x: r.minX, y: r.minY)),
                NSValue(point: CGPoint(x: r.maxX, y: r.minY)),
            ]
        }
    }
}
