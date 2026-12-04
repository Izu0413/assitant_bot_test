import AppKit
import SwiftUI

/// S14 パスワード入力。パスワードはどこにも保存しない
struct PasswordSheet: View {
    let fileName: String
    let onSubmit: (String) -> Bool
    let onCancel: () -> Void

    @State private var password = ""
    @State private var failed = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s6) {
            Label("パスワードが必要です", systemImage: "lock")
                .font(Tokens.Font.md)
                .foregroundStyle(Tokens.Color.text)
            Text("「\(fileName)」を開くにはパスワードを入力してください。")
                .font(Tokens.Font.base)
                .foregroundStyle(Tokens.Color.textMuted)
                .fixedSize(horizontal: false, vertical: true)
            SecureField("パスワード", text: $password)
                .focused($focused)
                .onSubmit(submit)
            if failed {
                Text("パスワードが違います。もう一度入力してください。")
                    .font(Tokens.Font.sm)
                    .foregroundStyle(Tokens.Color.danger)
            }
            HStack {
                Spacer()
                Button("閉じる", role: .cancel, action: onCancel)
                    .keyboardShortcut(.cancelAction)
                Button("開く", action: submit)
                    .keyboardShortcut(.defaultAction)
                    .disabled(password.isEmpty)
            }
        }
        .padding(Tokens.Space.s8)
        .frame(width: 400)
        .onAppear { focused = true }
    }

    private func submit() {
        guard !password.isEmpty else { return }
        failed = !onSubmit(password)
        password = ""
        if failed {
            NSAccessibility.post(element: NSApp as Any, notification: .announcementRequested,
                                 userInfo: [.announcement: "パスワードが違います"])
        }
    }
}
