import PDFKit
import XCTest
@testable import PDFDesk

final class AnnotationFactoryTests: XCTestCase {
    func testQuadPointsAreRelativeToUnionOriginInPDFOrder() {
        let rects = [
            CGRect(x: 100, y: 700, width: 200, height: 12),
            CGRect(x: 100, y: 684, width: 120, height: 12),
        ]
        let union = rects[0].union(rects[1])
        let points = AnnotationFactory.quadPoints(for: rects, relativeTo: union.origin).map(\.pointValue)

        XCTAssertEqual(points.count, 8)
        // 1行目：左上・右上・左下・右下
        XCTAssertEqual(points[0], CGPoint(x: 0, y: 28))
        XCTAssertEqual(points[1], CGPoint(x: 200, y: 28))
        XCTAssertEqual(points[2], CGPoint(x: 0, y: 16))
        XCTAssertEqual(points[3], CGPoint(x: 200, y: 16))
        // 2行目
        XCTAssertEqual(points[4], CGPoint(x: 0, y: 12))
        XCTAssertEqual(points[7], CGPoint(x: 120, y: 0))
    }

    func testHighlightCarriesIdentityAuthorAndBounds() throws {
        let rects = [CGRect(x: 50, y: 50, width: 100, height: 10)]
        let annotation = try XCTUnwrap(AnnotationFactory.highlight(
            lineRects: rects, color: .yellow, author: "テスト 太郎",
            date: Date(timeIntervalSince1970: 0), quotedText: nil))

        XCTAssertEqual(annotation.type, PDFAnnotationSubtype.highlight.rawValue)
        XCTAssertEqual(annotation.bounds, rects[0])
        XCTAssertEqual(annotation.userName, "テスト 太郎")
        XCTAssertNotNil(annotation.value(forAnnotationKey: .name))
        XCTAssertEqual(annotation.quadrilateralPoints?.count, 4)
    }

    func testNoRectsMakesNoHighlight() {
        XCTAssertNil(AnnotationFactory.highlight(lineRects: [], color: .yellow, author: "a",
                                                 date: Date(), quotedText: nil))
    }
}
