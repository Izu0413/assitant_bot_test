import AppKit
import SwiftUI

/// S08 署名の作成。試作では「手書き」だけ。入力・画像のタブは必須機能のマイルストーンで足す
struct SignatureSheet: View {
    let onCreate: (Data) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var strokes: [[CGPoint]] = []
    @State private var current: [CGPoint] = []

    private let padSize = CGSize(width: 480, height: 160)

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Space.s6) {
            Text("署名を作成")
                .font(Tokens.Font.lg)
                .foregroundStyle(Tokens.Color.text)
            Text("枠の中に、マウスかトラックパッドで署名を書いてください。作った署名は次回からも使えます。")
                .font(Tokens.Font.sm)
                .foregroundStyle(Tokens.Color.textMuted)

            SignatureStrokes(strokes: strokes + (current.count > 1 ? [current] : []))
                .frame(width: padSize.width, height: padSize.height)
                .background(Color(nsColor: Tokens.Annot.page))
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .fill(Tokens.Color.border)
                        .frame(height: 1)
                        .padding(.horizontal, Tokens.Space.s8)
                        .padding(.bottom, Tokens.Space.s8)
                        .accessibilityHidden(true)
                }
                .overlay(RoundedRectangle(cornerRadius: Tokens.Radius.md).stroke(Tokens.Color.borderInput, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in current.append(value.location) }
                        .onEnded { _ in
                            if current.count > 1 { strokes.append(current) }
                            current = []
                        }
                )
                .accessibilityLabel("署名を書く場所")
                .accessibilityHint("VoiceOver をお使いの場合は、入力で署名を作る機能を今後追加します")

            HStack {
                Button("書き直す") {
                    strokes = []
                    current = []
                }
                .disabled(strokes.isEmpty)
                Spacer()
                Button("キャンセル", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("作成して置く") {
                    if let png = renderPNG() {
                        onCreate(png)
                    }
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(strokes.isEmpty)
            }
        }
        .padding(Tokens.Space.s8)
        .frame(width: padSize.width + Tokens.Space.s8 * 2)
    }

    /// 書いた線だけを、余白を少し残して切り抜いた透明背景の PNG にする
    @MainActor
    private func renderPNG() -> Data? {
        let scale: CGFloat = 3
        let renderer = ImageRenderer(content: SignatureStrokes(strokes: strokes)
            .frame(width: padSize.width, height: padSize.height))
        renderer.scale = scale
        guard let full = renderer.cgImage else { return nil }

        let points = strokes.flatMap { $0 }
        guard let minX = points.map(\.x).min(), let maxX = points.map(\.x).max(),
              let minY = points.map(\.y).min(), let maxY = points.map(\.y).max() else { return nil }
        let margin: CGFloat = 6
        let box = CGRect(x: minX - margin, y: minY - margin,
                         width: maxX - minX + margin * 2, height: maxY - minY + margin * 2)
            .intersection(CGRect(origin: .zero, size: padSize))
        let pixelBox = CGRect(x: box.minX * scale, y: box.minY * scale,
                              width: box.width * scale, height: box.height * scale).integral
        let cropped = full.cropping(to: pixelBox) ?? full
        return NSBitmapImageRep(cgImage: cropped).representation(using: .png, properties: [:])
    }
}

/// 署名の線を描くだけの View。画面表示と PNG 書き出しの両方で使う
struct SignatureStrokes: View {
    let strokes: [[CGPoint]]

    var body: some View {
        Canvas { context, _ in
            for stroke in strokes where stroke.count > 1 {
                var path = Path()
                path.addLines(stroke)
                context.stroke(path,
                               with: .color(Color(nsColor: Tokens.Annot.inkBlack)),
                               style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            }
        }
    }
}
