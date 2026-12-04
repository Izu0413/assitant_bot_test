import AppKit
import SwiftUI

// 独自部品の土台。仕様は replica/design/components.md。
// 色や大きさは Tokens.* だけを使い、値を直接書かない。

// MARK: - ToolButton

struct ToolButton: View {
    let title: String
    let systemImage: String
    var showsLabel = false
    var isSelected = false
    var isEnabled = true
    var disabledReason: String?
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: Tokens.Space.s3) {
                Image(systemName: systemImage)
                    .frame(width: 16, height: 16)
                if showsLabel {
                    Text(title).font(Tokens.Font.sm)
                }
            }
            .foregroundStyle(isSelected ? Tokens.Color.accent : Tokens.Color.text)
            .padding(.horizontal, Tokens.Space.s4)
            .frame(minWidth: Tokens.Layout.hitTargetMin, minHeight: Tokens.Layout.hitTargetMin)
            .background(
                RoundedRectangle(cornerRadius: Tokens.Radius.md)
                    .fill(background)
            )
            .contentShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .onHover { isHovering = $0 }
        .help(isEnabled ? title : (disabledReason ?? title))
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var background: Color {
        if isSelected { return Tokens.Color.selection }
        if isHovering && isEnabled { return Tokens.Color.border.opacity(0.6) }
        return .clear
    }
}

// MARK: - PanelHeader

struct PanelHeader<Actions: View>: View {
    let title: String
    var count: Int?
    @ViewBuilder var actions: () -> Actions

    var body: some View {
        HStack(spacing: Tokens.Space.s4) {
            Text(title)
                .font(Tokens.Font.md)
                .foregroundStyle(Tokens.Color.text)
                .accessibilityAddTraits(.isHeader)
            if let count {
                Text("\(count)")
                    .font(Tokens.Font.sm)
                    .foregroundStyle(Tokens.Color.textMuted)
            }
            Spacer()
            actions()
        }
        .padding(.horizontal, Tokens.Space.s6)
        .padding(.vertical, Tokens.Space.s4)
        .overlay(alignment: .bottom) {
            Rectangle().fill(Tokens.Color.border).frame(height: 1)
        }
    }
}

extension PanelHeader where Actions == EmptyView {
    init(title: String, count: Int? = nil) {
        self.init(title: title, count: count, actions: { EmptyView() })
    }
}

// MARK: - CommentCard

struct CommentCardModel: Identifiable {
    enum Kind: String { case highlight, underline, strikeout, note, freetext, ink, shape }
    enum Status: String { case none, accepted, rejected, cancelled, completed }

    let id: String
    var kind: Kind
    var author: String
    var date: Date
    var page: Int
    var quotedText: String?
    var body: String
    var replyCount: Int
    var isUnread: Bool
    var isResolved: Bool
    var status: Status
}

struct CommentCard: View {
    let model: CommentCardModel
    var isSelected = false
    var onToggleResolved: () -> Void = {}

    var body: some View {
        HStack(alignment: .top, spacing: Tokens.Space.s4) {
            Circle()
                .fill(model.isUnread ? Tokens.Color.accent : .clear)
                .frame(width: 6, height: 6)
                .padding(.top, 6)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Tokens.Space.s2) {
                HStack(spacing: Tokens.Space.s3) {
                    Image(systemName: icon).foregroundStyle(Tokens.Color.textMuted)
                    Text(model.author).font(Tokens.Font.baseStrong)
                    Text(model.date, format: .dateTime.month().day().hour().minute())
                        .font(Tokens.Font.sm)
                        .foregroundStyle(Tokens.Color.textMuted)
                    Spacer()
                    if model.status != .none {
                        StatusBadge(status: model.status)
                    }
                    Button(action: onToggleResolved) {
                        Image(systemName: model.isResolved ? "checkmark.circle.fill" : "checkmark.circle")
                            .foregroundStyle(model.isResolved ? Tokens.Color.success : Tokens.Color.textMuted)
                    }
                    .buttonStyle(.plain)
                    .help(model.isResolved ? "未解決に戻す" : "解決済みにする")
                    .accessibilityLabel(model.isResolved ? "未解決に戻す" : "解決済みにする")
                }
                if let quoted = model.quotedText, !quoted.isEmpty {
                    Text(quoted)
                        .font(Tokens.Font.sm)
                        .foregroundStyle(Tokens.Color.textMuted)
                        .lineLimit(2)
                        .padding(.leading, Tokens.Space.s4)
                        .overlay(alignment: .leading) {
                            Rectangle().fill(Tokens.Color.border).frame(width: 2)
                        }
                }
                if !model.body.isEmpty {
                    Text(model.body)
                        .font(Tokens.Font.base)
                        .foregroundStyle(model.isResolved ? Tokens.Color.textMuted : Tokens.Color.text)
                }
                Text("\(model.page) ページ" + (model.replyCount > 0 ? "・返信 \(model.replyCount) 件" : ""))
                    .font(Tokens.Font.xs)
                    .foregroundStyle(Tokens.Color.textMuted)
            }
        }
        .padding(Tokens.Space.s5)
        .background(
            RoundedRectangle(cornerRadius: Tokens.Radius.md)
                .fill(isSelected ? Tokens.Color.selection : Tokens.Color.bg)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Tokens.Radius.md)
                .stroke(Tokens.Color.border, lineWidth: 1)
        )
        .tokenShadow(Tokens.Shadows.card)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    private var icon: String {
        switch model.kind {
        case .highlight: return "highlighter"
        case .underline: return "underline"
        case .strikeout: return "strikethrough"
        case .note: return "note.text"
        case .freetext: return "character.textbox"
        case .ink: return "scribble"
        case .shape: return "square.on.circle"
        }
    }

    private var kindName: String {
        switch model.kind {
        case .highlight: return "ハイライト"
        case .underline: return "下線"
        case .strikeout: return "取り消し線"
        case .note: return "付箋"
        case .freetext: return "テキストボックス"
        case .ink: return "手書き"
        case .shape: return "図形"
        }
    }

    private var accessibilitySummary: String {
        var parts = [kindName, model.author,
                     model.date.formatted(.dateTime.month().day()),
                     "\(model.page) ページ"]
        if model.isUnread { parts.append("未読") }
        if model.isResolved { parts.append("解決済み") }
        if !model.body.isEmpty { parts.append(model.body) }
        return parts.joined(separator: "、")
    }
}

struct StatusBadge: View {
    let status: CommentCardModel.Status

    var body: some View {
        Text(label)
            .font(Tokens.Font.xs)
            .foregroundStyle(color)
            .padding(.horizontal, Tokens.Space.s3)
            .padding(.vertical, Tokens.Space.s1)
            .overlay(Capsule().stroke(color, lineWidth: 1))
    }

    private var label: String {
        switch status {
        case .none: return ""
        case .accepted: return "承認"
        case .rejected: return "却下"
        case .cancelled: return "取消"
        case .completed: return "完了"
        }
    }

    private var color: Color {
        switch status {
        case .accepted, .completed: return Tokens.Color.success
        case .rejected: return Tokens.Color.danger
        case .cancelled, .none: return Tokens.Color.textMuted
        }
    }
}

// MARK: - InfoBar

struct InfoBar: View {
    enum Style { case info, warning }

    let style: Style
    let message: String
    var actionTitle: String?
    var action: () -> Void = {}
    var onClose: (() -> Void)?

    var body: some View {
        HStack(spacing: Tokens.Space.s4) {
            Image(systemName: style == .info ? "info.circle" : "exclamationmark.triangle")
                .accessibilityHidden(true)
            Text(message).font(Tokens.Font.sm)
            Spacer()
            if let actionTitle {
                Button(actionTitle, action: action).controlSize(.small)
            }
            if let onClose {
                Button(action: onClose) { Image(systemName: "xmark") }
                    .buttonStyle(.plain)
                    .help("閉じる")
                    .accessibilityLabel("通知を閉じる")
            }
        }
        .foregroundStyle(style == .info ? Tokens.Color.text : Tokens.Color.warningText)
        .padding(.horizontal, Tokens.Space.s6)
        .padding(.vertical, Tokens.Space.s4)
        .frame(maxWidth: .infinity)
        .background(style == .info ? Tokens.Color.infoBarBg : Tokens.Color.warningBarBg)
        .accessibilityElement(children: .contain)
        .onAppear {
            NSAccessibility.post(
                element: NSApp as Any,
                notification: .announcementRequested,
                userInfo: [.announcement: message, .priority: NSAccessibilityPriorityLevel.high.rawValue]
            )
        }
    }
}

// MARK: - ColorSwatchPicker

struct ColorSwatchPicker: View {
    let colors: [(name: String, color: NSColor)]
    @Binding var selection: Int

    var body: some View {
        HStack(spacing: Tokens.Space.s3) {
            ForEach(colors.indices, id: \.self) { i in
                Button { selection = i } label: {
                    Circle()
                        .fill(Color(nsColor: colors[i].color))
                        .frame(width: 18, height: 18)
                        .overlay(Circle().stroke(Tokens.Color.border, lineWidth: 1))
                        .padding(3)
                        .overlay(
                            Circle().stroke(selection == i ? Tokens.Color.accent : .clear, lineWidth: 2)
                        )
                }
                .buttonStyle(.plain)
                .help(colors[i].name)
                .accessibilityLabel(colors[i].name)
                .accessibilityAddTraits(selection == i ? .isSelected : [])
            }
        }
    }
}

// MARK: - EmptyState

struct EmptyStateView: View {
    let systemImage: String
    let message: String
    var actionTitle: String?
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: Tokens.Space.s5) {
            Image(systemName: systemImage)
                .font(.system(size: 32))
                .foregroundStyle(Tokens.Color.textMuted)
                .accessibilityHidden(true)
            Text(message)
                .font(Tokens.Font.base)
                .foregroundStyle(Tokens.Color.textMuted)
                .multilineTextAlignment(.center)
            if let actionTitle {
                Button(actionTitle, action: action)
            }
        }
        .padding(Tokens.Space.s8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - PageControls

struct PageControls: View {
    @Binding var page: Int
    let pageCount: Int
    @Binding var zoomPercent: Int
    var onFitWidth: () -> Void = {}

    @State private var pageText = ""

    var body: some View {
        HStack(spacing: Tokens.Space.s4) {
            Button { page = max(1, page - 1) } label: { Image(systemName: "chevron.up") }
                .help("前のページ").accessibilityLabel("前のページ")
                .disabled(page <= 1)
            TextField("", text: $pageText)
                .frame(width: 36)
                .multilineTextAlignment(.center)
                .onSubmit {
                    if let n = Int(pageText), (1...max(pageCount, 1)).contains(n) { page = n }
                    pageText = "\(page)"
                }
                .accessibilityLabel("ページ番号")
            Text("/ \(pageCount)").foregroundStyle(Tokens.Color.textMuted)
            Button { page = min(pageCount, page + 1) } label: { Image(systemName: "chevron.down") }
                .help("次のページ").accessibilityLabel("次のページ")
                .disabled(page >= pageCount)
            Divider().frame(height: 16)
            Button { zoomPercent = max(10, zoomPercent - 10) } label: { Image(systemName: "minus.magnifyingglass") }
                .help("縮小").accessibilityLabel("縮小")
            Text("\(zoomPercent)%").monospacedDigit().frame(minWidth: 44)
            Button { zoomPercent = min(800, zoomPercent + 10) } label: { Image(systemName: "plus.magnifyingglass") }
                .help("拡大").accessibilityLabel("拡大")
            Button(action: onFitWidth) { Image(systemName: "arrow.left.and.right") }
                .help("幅に合わせる").accessibilityLabel("幅に合わせる")
        }
        .buttonStyle(.plain)
        .font(Tokens.Font.sm)
        .padding(.horizontal, Tokens.Space.s6)
        .padding(.vertical, Tokens.Space.s3)
        .background(Capsule().fill(Tokens.Color.surface.opacity(0.95)))
        .tokenShadow(Tokens.Shadows.pop)
        .onAppear { pageText = "\(page)" }
        .onChange(of: page) { _, newValue in pageText = "\(newValue)" }
    }
}
