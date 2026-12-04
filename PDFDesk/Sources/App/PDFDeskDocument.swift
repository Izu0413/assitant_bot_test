import AppKit
import PDFKit
import SwiftUI
import UniformTypeIdentifiers

enum ToolMode {
    case select
    case placingSignature(SavedSignature)
}

/// 1つの PDF ファイル。正本は PDF（architecture.md の「ファイルが正本」）。
/// 変更はすべて UndoManager に登録する。登録すると SwiftUI が「未保存」と判断し、保存や取り消しが効く。
final class PDFDeskDocument: ReferenceFileDocument {
    static var readableContentTypes: [UTType] { [.pdf] }

    let pdf: PDFDocument

    @Published var isLocked: Bool
    @Published var mode: ToolMode = .select
    @Published var currentPageIndex = 0
    @Published var zoomPercent = 100

    /// 表示中の PDFView。選択中の文字を読むため・表示を更新するために使う
    weak var pdfView: PDFView?

    /// 「新規」から作ったときの白紙（A4 1ページ）
    init() {
        pdf = PDFDocument()
        let a4 = NSSize(width: 595, height: 842)
        let blank = NSImage(size: a4, flipped: false) { rect in
            NSColor.white.setFill()
            rect.fill()
            return true
        }
        if let page = PDFPage(image: blank) {
            pdf.insert(page, at: 0)
        }
        isLocked = false
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents,
              let document = PDFDocument(data: data) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        pdf = document
        isLocked = document.isLocked
    }

    func snapshot(contentType: UTType) throws -> Data {
        if pdf.isEncrypted {
            // 暗号化したまま書き戻す方法は未実装。黙って暗号化を外さないよう、保存を止める
            throw CocoaError(.fileWriteNoPermission, userInfo: [
                NSLocalizedDescriptionKey: "パスワード付きの PDF の保存にはまだ対応していません。",
            ])
        }
        guard let data = SignatureBurner.flattenedData(of: pdf) else {
            throw CocoaError(.fileWriteUnknown)
        }
        return data
    }

    func fileWrapper(snapshot: Data, configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: snapshot)
    }

    // MARK: - 状態

    var isPlacingSignature: Bool {
        if case .placingSignature = mode { return true }
        return false
    }

    /// 注釈（ハイライト・署名）を追加してよいか
    var canAnnotate: Bool { !isLocked && pdf.allowsCommenting }

    // MARK: - パスワード（S14）

    func unlock(password: String) -> Bool {
        guard pdf.unlock(withPassword: password) else { return false }
        isLocked = false
        // 鍵がかかった状態で読み込んだ PDFView に、解除後の内容を描き直させる
        pdfView?.document = nil
        pdfView?.document = pdf
        return true
    }

    // MARK: - 注釈の追加と削除（取り消し対応）

    func add(_ items: [(PDFAnnotation, PDFPage)], undoManager: UndoManager?, actionName: String) {
        for (annotation, page) in items {
            page.addAnnotation(annotation)
        }
        undoManager?.registerUndo(withTarget: self) { document in
            document.remove(items, undoManager: undoManager, actionName: actionName)
        }
        undoManager?.setActionName(actionName)
    }

    func remove(_ items: [(PDFAnnotation, PDFPage)], undoManager: UndoManager?, actionName: String) {
        for (annotation, page) in items {
            page.removeAnnotation(annotation)
        }
        undoManager?.registerUndo(withTarget: self) { document in
            document.add(items, undoManager: undoManager, actionName: actionName)
        }
        undoManager?.setActionName(actionName)
    }

    func setBounds(_ bounds: CGRect, of annotation: PDFAnnotation, previous: CGRect,
                   undoManager: UndoManager?, actionName: String) {
        annotation.bounds = bounds
        undoManager?.registerUndo(withTarget: self) { document in
            document.setBounds(previous, of: annotation, previous: bounds,
                               undoManager: undoManager, actionName: actionName)
        }
        undoManager?.setActionName(actionName)
    }

    // MARK: - F03 ハイライト

    /// 選択中の文字にハイライトを付ける。選択がなければ false
    @discardableResult
    func highlightSelection(undoManager: UndoManager?) -> Bool {
        guard canAnnotate, let selection = pdfView?.currentSelection else { return false }
        let items = AnnotationFactory.highlights(
            for: selection,
            color: Tokens.Annot.yellow,
            author: AuthorName.current
        )
        guard !items.isEmpty else { return false }
        add(items, undoManager: undoManager, actionName: "ハイライト")
        pdfView?.clearSelection()
        return true
    }

    // MARK: - F07 署名

    /// 署名を置くモードのときに、クリックされた位置へ署名を置く。置いたら true
    func placePendingSignature(on page: PDFPage, at point: CGPoint, undoManager: UndoManager?) -> Bool {
        guard case .placingSignature(let signature) = mode, canAnnotate else { return false }
        let width = Tokens.Layout.signatureDefaultWidth
        let height = width / max(signature.aspectRatio, 0.1)
        let rect = CGRect(x: point.x - width / 2, y: point.y - height / 2, width: width, height: height)
        let annotation = SignatureAnnotation(bounds: rect, image: signature.image, signatureID: signature.id)
        add([(annotation, page)], undoManager: undoManager, actionName: "署名を配置")
        mode = .select
        return true
    }

    // MARK: - 表示

    func fitWidth() {
        pdfView?.autoScales = true
    }
}
