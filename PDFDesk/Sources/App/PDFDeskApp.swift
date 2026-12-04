import SwiftUI

@main
struct PDFDeskApp: App {
    var body: some Scene {
        // 起動すると macOS 標準の「開く」パネルが出る。
        // 最近使った書類は「ファイル > 最近使った項目を開く」（OS 標準）。独自のホーム画面 S01 は後のマイルストーンで作る
        DocumentGroup(newDocument: { PDFDeskDocument() }) { file in
            DocumentScreen(document: file.document)
                .frame(minWidth: Tokens.Layout.windowMinWidth, minHeight: Tokens.Layout.windowMinHeight)
        }

        #if DEBUG
        Window("部品一覧（開発用）", id: "component-gallery") {
            ComponentGallery()
        }
        #endif
    }
}

enum AuthorName {
    /// 注釈の作成者名。設定画面ができるまでは Mac のフルネームを使う
    static var current: String {
        let full = NSFullUserName()
        return full.isEmpty ? NSUserName() : full
    }
}
