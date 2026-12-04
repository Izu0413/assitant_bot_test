import AppKit
import PDFKit
import SwiftUI

/// PDFKit の PDFView に、署名を置く・動かす操作を足したもの
final class DeskPDFView: PDFView {
    /// クリックされたページと位置（ページ座標）。処理したら true を返す
    var onClickOnPage: ((PDFPage, CGPoint) -> Bool)?
    /// 署名を動かし終わったとき（注釈, 動かす前, 動かした後）
    var onMoveSignature: ((SignatureAnnotation, CGRect, CGRect) -> Void)?

    private var dragging: (annotation: SignatureAnnotation, startBounds: CGRect, startPoint: CGPoint)?

    override func mouseDown(with event: NSEvent) {
        let viewPoint = convert(event.locationInWindow, from: nil)
        if let page = page(for: viewPoint, nearest: true) {
            let pagePoint = convert(viewPoint, to: page)
            if let handler = onClickOnPage, handler(page, pagePoint) {
                return
            }
            if let signature = page.annotation(at: pagePoint) as? SignatureAnnotation {
                dragging = (signature, signature.bounds, pagePoint)
                NSCursor.closedHand.push()
                return
            }
        }
        super.mouseDown(with: event)
    }

    override func mouseDragged(with event: NSEvent) {
        guard let drag = dragging, let page = drag.annotation.page else {
            super.mouseDragged(with: event)
            return
        }
        let point = convert(convert(event.locationInWindow, from: nil), to: page)
        drag.annotation.bounds = drag.startBounds.offsetBy(dx: point.x - drag.startPoint.x,
                                                           dy: point.y - drag.startPoint.y)
    }

    override func mouseUp(with event: NSEvent) {
        guard let drag = dragging else {
            super.mouseUp(with: event)
            return
        }
        dragging = nil
        NSCursor.pop()
        if drag.annotation.bounds != drag.startBounds {
            onMoveSignature?(drag.annotation, drag.startBounds, drag.annotation.bounds)
        }
    }
}

struct PDFCanvasView: NSViewRepresentable {
    @ObservedObject var document: PDFDeskDocument
    let undoManager: UndoManager?

    func makeCoordinator() -> Coordinator {
        Coordinator(document: document)
    }

    func makeNSView(context: Context) -> DeskPDFView {
        let view = DeskPDFView()
        view.document = document.pdf
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displaysPageBreaks = true
        view.backgroundColor = Tokens.AppKitColor.canvas
        document.pdfView = view
        context.coordinator.attach(to: view)
        return view
    }

    func updateNSView(_ view: DeskPDFView, context: Context) {
        context.coordinator.undoManager = undoManager

        if let page = document.pdf.page(at: document.currentPageIndex), view.currentPage != page {
            view.go(to: page)
        }
        let shownPercent = Int((view.scaleFactor * 100).rounded())
        if shownPercent != document.zoomPercent {
            view.scaleFactor = CGFloat(document.zoomPercent) / 100
        }
    }

    static func dismantleNSView(_ view: DeskPDFView, coordinator: Coordinator) {
        NotificationCenter.default.removeObserver(coordinator)
    }

    final class Coordinator: NSObject {
        let document: PDFDeskDocument
        var undoManager: UndoManager?

        init(document: PDFDeskDocument) {
            self.document = document
        }

        func attach(to view: DeskPDFView) {
            NotificationCenter.default.addObserver(self, selector: #selector(pageChanged(_:)),
                                                   name: .PDFViewPageChanged, object: view)
            NotificationCenter.default.addObserver(self, selector: #selector(scaleChanged(_:)),
                                                   name: .PDFViewScaleChanged, object: view)
            view.onClickOnPage = { [weak self] page, point in
                guard let self else { return false }
                return self.document.placePendingSignature(on: page, at: point, undoManager: self.undoManager)
            }
            view.onMoveSignature = { [weak self] annotation, old, new in
                guard let self else { return }
                self.document.setBounds(new, of: annotation, previous: old,
                                        undoManager: self.undoManager, actionName: "署名を移動")
            }
        }

        @objc private func pageChanged(_ notification: Notification) {
            guard let view = notification.object as? PDFView,
                  let page = view.currentPage,
                  let pdf = view.document else { return }
            let index = pdf.index(for: page)
            DispatchQueue.main.async { [document] in
                if document.currentPageIndex != index { document.currentPageIndex = index }
            }
        }

        @objc private func scaleChanged(_ notification: Notification) {
            guard let view = notification.object as? PDFView else { return }
            let percent = Int((view.scaleFactor * 100).rounded())
            DispatchQueue.main.async { [document] in
                if document.zoomPercent != percent { document.zoomPercent = percent }
            }
        }
    }
}
