import SwiftUI

// 独自部品を単独で並べて確認するための画面（Web 版の /design ページに当たる）。
// Xcode のプレビューでライトとダークの両方を見る。アプリのデバッグメニューからも開けるようにする予定。

struct ComponentGallery: View {
    @State private var swatch = 0
    @State private var page = 3
    @State private var zoom = 100
    @State private var resolved = false

    private let sample = CommentCardModel(
        id: "c1", kind: .highlight, author: "山田 花子",
        date: Date(timeIntervalSince1970: 1_796_380_800), page: 3,
        quotedText: "支払期日は請求書発行日から30日以内とする。",
        body: "45日に延ばせるか先方に確認お願いします。",
        replyCount: 2, isUnread: true, isResolved: false, status: .none
    )

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.Space.s8) {
                section("ToolButton") {
                    HStack(spacing: Tokens.Space.s3) {
                        ToolButton(title: "ハイライト", systemImage: "highlighter", isSelected: true) {}
                        ToolButton(title: "付箋", systemImage: "note.text") {}
                        ToolButton(title: "手書き", systemImage: "scribble", showsLabel: true) {}
                        ToolButton(title: "署名", systemImage: "signature", isEnabled: false,
                                   disabledReason: "この PDF は署名が許可されていません") {}
                    }
                }

                section("PanelHeader") {
                    PanelHeader(title: "コメント", count: 12) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                        Image(systemName: "ellipsis.circle")
                    }
                    .frame(width: Tokens.Layout.sidePaneWidth)
                }

                section("CommentCard") {
                    VStack(spacing: Tokens.Space.s4) {
                        CommentCard(model: sample)
                        CommentCard(model: withChanges(sample) { $0.isUnread = false; $0.status = .accepted },
                                    isSelected: true)
                        CommentCard(model: withChanges(sample) { $0.isUnread = false; $0.isResolved = resolved },
                                    onToggleResolved: { resolved.toggle() })
                    }
                    .frame(width: Tokens.Layout.sidePaneWidth)
                }

                section("InfoBar") {
                    VStack(spacing: 0) {
                        InfoBar(style: .info, message: "この文書には入力欄があります。", onClose: {})
                        InfoBar(style: .warning, message: "このファイルは他の場所で変更されました。",
                                actionTitle: "再読み込み", onClose: {})
                    }
                }

                section("ColorSwatchPicker") {
                    ColorSwatchPicker(colors: [
                        ("黄", Tokens.Annot.yellow), ("緑", Tokens.Annot.green), ("青", Tokens.Annot.blue),
                        ("ピンク", Tokens.Annot.pink), ("オレンジ", Tokens.Annot.orange),
                    ], selection: $swatch)
                }

                section("PageControls") {
                    PageControls(page: $page, pageCount: 12, zoomPercent: $zoom)
                }

                section("EmptyState") {
                    EmptyStateView(systemImage: "text.bubble",
                                   message: "コメントはまだありません。\n文字を選んでハイライトするか、付箋を置いてください。")
                        .frame(width: Tokens.Layout.sidePaneWidth, height: 200)
                        .background(Tokens.Color.surface)
                }
            }
            .padding(Tokens.Space.s8)
        }
        .background(Tokens.Color.bg)
    }

    private func section<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s4) {
            Text(title).font(Tokens.Font.lg).foregroundStyle(Tokens.Color.text)
            content()
        }
    }

    private func withChanges(_ m: CommentCardModel, _ change: (inout CommentCardModel) -> Void) -> CommentCardModel {
        var copy = m
        change(&copy)
        return copy
    }
}

#Preview("Light") {
    ComponentGallery().frame(width: 720, height: 900).preferredColorScheme(.light)
}

#Preview("Dark") {
    ComponentGallery().frame(width: 720, height: 900).preferredColorScheme(.dark)
}
