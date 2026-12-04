import AppKit
import PDFKit
import SwiftUI

/// S02 文書ビュー（試作）。ツールバーにハイライトと署名だけを置く。
/// 左のツールパネル・右のナビゲーションパネル（S03〜S05）は必須機能のマイルストーンで足す
struct DocumentScreen: View {
    @ObservedObject var document: PDFDeskDocument
    @ObservedObject private var signatures = SignatureStore.shared
    @Environment(\.undoManager) private var undoManager

    @State private var showingSignatureSheet = false
    @State private var notice: String?

    var body: some View {
        VStack(spacing: 0) {
            if document.isPlacingSignature {
                InfoBar(style: .info,
                        message: "署名を置く場所をクリックしてください。やめるときは esc キー。",
                        onClose: { document.mode = .select })
            }
            if !document.isLocked && !document.pdf.allowsCommenting {
                InfoBar(style: .warning,
                        message: "この PDF は作成者の設定により、ハイライトや署名を追加できません。")
            }
            if let notice {
                InfoBar(style: .info, message: notice, onClose: { self.notice = nil })
            }

            ZStack(alignment: .bottom) {
                PDFCanvasView(document: document, undoManager: undoManager)
                if !document.isLocked && document.pdf.pageCount > 0 {
                    PageControls(page: pageBinding,
                                 pageCount: document.pdf.pageCount,
                                 zoomPercent: $document.zoomPercent,
                                 onFitWidth: { document.fitWidth() })
                        .padding(.bottom, Tokens.Space.s6)
                }
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    if !document.highlightSelection(undoManager: undoManager) {
                        notice = "ハイライトする文字を、先にドラッグして選んでください。"
                    } else {
                        notice = nil
                    }
                } label: {
                    Label("ハイライト", systemImage: "highlighter")
                }
                .keyboardShortcut("h", modifiers: [.command, .shift])
                .disabled(!document.canAnnotate)
                .help("選んだ文字をハイライト（⇧⌘H）")

                Menu {
                    ForEach(Array(signatures.items.enumerated()), id: \.element.id) { index, signature in
                        Button {
                            document.mode = .placingSignature(signature)
                        } label: {
                            Label {
                                Text("署名 \(index + 1)")
                            } icon: {
                                Image(nsImage: signature.image)
                            }
                        }
                    }
                    if !signatures.items.isEmpty {
                        Divider()
                    }
                    Button("新しい署名を作成…") { showingSignatureSheet = true }
                } label: {
                    Label("署名", systemImage: "signature")
                }
                .disabled(!document.canAnnotate)
                .help("署名を作成して文書に置く")
            }
        }
        .sheet(isPresented: $showingSignatureSheet) {
            SignatureSheet { png in
                do {
                    let signature = try signatures.add(pngData: png)
                    document.mode = .placingSignature(signature)
                } catch {
                    notice = "署名を保存できませんでした。もう一度お試しください。"
                }
            }
        }
        .sheet(isPresented: .constant(document.isLocked)) {
            PasswordSheet(
                fileName: document.pdf.documentURL?.lastPathComponent ?? "この PDF",
                onSubmit: { document.unlock(password: $0) },
                onCancel: { NSApp.mainWindow?.performClose(nil) }
            )
        }
        .onExitCommand {
            if document.isPlacingSignature { document.mode = .select }
        }
    }

    private var pageBinding: Binding<Int> {
        Binding(
            get: { document.currentPageIndex + 1 },
            set: { document.currentPageIndex = max(0, min(document.pdf.pageCount - 1, $0 - 1)) }
        )
    }
}
