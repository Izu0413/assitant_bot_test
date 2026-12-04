// このファイルは replica/design/gen_swift.py が tokens.json から作る。直接編集しない。
import AppKit
import SwiftUI

enum Tokens {
    /// AppKit 用の画面の色（PDFView の背景など）。ライト・ダークで自動的に切り替わる。
    enum AppKitColor {
        static let bg = dynamic("bg", light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1), dark: NSColor(srgbRed: 0.1176, green: 0.1176, blue: 0.1255, alpha: 1))
        static let surface = dynamic("surface", light: NSColor(srgbRed: 0.9569, green: 0.9569, blue: 0.9647, alpha: 1), dark: NSColor(srgbRed: 0.1647, green: 0.1647, blue: 0.1765, alpha: 1))
        static let canvas = dynamic("canvas", light: NSColor(srgbRed: 0.8902, green: 0.8902, blue: 0.9098, alpha: 1), dark: NSColor(srgbRed: 0.0706, green: 0.0706, blue: 0.0784, alpha: 1))
        static let border = dynamic("border", light: NSColor(srgbRed: 0.8510, green: 0.8510, blue: 0.8706, alpha: 1), dark: NSColor(srgbRed: 0.2275, green: 0.2275, blue: 0.2471, alpha: 1))
        static let borderInput = dynamic("border-input", light: NSColor(srgbRed: 0.5412, green: 0.5412, blue: 0.5765, alpha: 1), dark: NSColor(srgbRed: 0.5569, green: 0.5569, blue: 0.5882, alpha: 1))
        static let text = dynamic("text", light: NSColor(srgbRed: 0.1137, green: 0.1137, blue: 0.1216, alpha: 1), dark: NSColor(srgbRed: 0.9490, green: 0.9490, blue: 0.9608, alpha: 1))
        static let textMuted = dynamic("text-muted", light: NSColor(srgbRed: 0.3686, green: 0.3686, blue: 0.4000, alpha: 1), dark: NSColor(srgbRed: 0.6588, green: 0.6588, blue: 0.6902, alpha: 1))
        static let accent = dynamic("accent", light: NSColor(srgbRed: 0.1843, green: 0.3569, blue: 0.9176, alpha: 1), dark: NSColor(srgbRed: 0.5412, green: 0.6431, blue: 1.0000, alpha: 1))
        static let onAccent = dynamic("on-accent", light: NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1), dark: NSColor(srgbRed: 0.0431, green: 0.0627, blue: 0.1255, alpha: 1))
        static let selection = dynamic("selection", light: NSColor(srgbRed: 0.8392, green: 0.8902, blue: 1.0000, alpha: 1), dark: NSColor(srgbRed: 0.1725, green: 0.2275, blue: 0.4000, alpha: 1))
        static let danger = dynamic("danger", light: NSColor(srgbRed: 0.7765, green: 0.1843, blue: 0.1843, alpha: 1), dark: NSColor(srgbRed: 1.0000, green: 0.4824, blue: 0.4824, alpha: 1))
        static let success = dynamic("success", light: NSColor(srgbRed: 0.1216, green: 0.4784, blue: 0.3020, alpha: 1), dark: NSColor(srgbRed: 0.2980, green: 0.7647, blue: 0.5412, alpha: 1))
        static let warningText = dynamic("warning-text", light: NSColor(srgbRed: 0.4784, green: 0.2941, blue: 0.0000, alpha: 1), dark: NSColor(srgbRed: 0.9608, green: 0.7686, blue: 0.3176, alpha: 1))
        static let infoBarBg = dynamic("info-bar-bg", light: NSColor(srgbRed: 0.9098, green: 0.9412, blue: 0.9961, alpha: 1), dark: NSColor(srgbRed: 0.1216, green: 0.1647, blue: 0.2667, alpha: 1))
        static let warningBarBg = dynamic("warning-bar-bg", light: NSColor(srgbRed: 1.0000, green: 0.9569, blue: 0.8196, alpha: 1), dark: NSColor(srgbRed: 0.2275, green: 0.1882, blue: 0.0627, alpha: 1))

        private static func dynamic(_ name: String, light: NSColor, dark: NSColor) -> NSColor {
            NSColor(name: NSColor.Name("pdfdesk." + name)) { appearance in
                let match = appearance.bestMatch(from: [.aqua, .darkAqua, .vibrantLight, .vibrantDark])
                return (match == .darkAqua || match == .vibrantDark) ? dark : light
            }
        }
    }

    /// SwiftUI 用の画面の色。
    enum Color {
        static let bg = SwiftUI.Color(nsColor: AppKitColor.bg)
        static let surface = SwiftUI.Color(nsColor: AppKitColor.surface)
        static let canvas = SwiftUI.Color(nsColor: AppKitColor.canvas)
        static let border = SwiftUI.Color(nsColor: AppKitColor.border)
        static let borderInput = SwiftUI.Color(nsColor: AppKitColor.borderInput)
        static let text = SwiftUI.Color(nsColor: AppKitColor.text)
        static let textMuted = SwiftUI.Color(nsColor: AppKitColor.textMuted)
        static let accent = SwiftUI.Color(nsColor: AppKitColor.accent)
        static let onAccent = SwiftUI.Color(nsColor: AppKitColor.onAccent)
        static let selection = SwiftUI.Color(nsColor: AppKitColor.selection)
        static let danger = SwiftUI.Color(nsColor: AppKitColor.danger)
        static let success = SwiftUI.Color(nsColor: AppKitColor.success)
        static let warningText = SwiftUI.Color(nsColor: AppKitColor.warningText)
        static let infoBarBg = SwiftUI.Color(nsColor: AppKitColor.infoBarBg)
        static let warningBarBg = SwiftUI.Color(nsColor: AppKitColor.warningBarBg)
    }

    /// PDF に書き込む注釈の色。ページは常に白なのでテーマで変えない。
    enum Annot {
        static let pageText = NSColor(srgbRed: 0.0000, green: 0.0000, blue: 0.0000, alpha: 1)
        static let yellow = NSColor(srgbRed: 1.0000, green: 0.8941, blue: 0.3608, alpha: 1)
        static let green = NSColor(srgbRed: 0.5569, green: 0.8784, blue: 0.4784, alpha: 1)
        static let blue = NSColor(srgbRed: 0.4863, green: 0.7686, blue: 1.0000, alpha: 1)
        static let pink = NSColor(srgbRed: 1.0000, green: 0.6196, blue: 0.8118, alpha: 1)
        static let orange = NSColor(srgbRed: 1.0000, green: 0.7020, blue: 0.3608, alpha: 1)
        static let red = NSColor(srgbRed: 0.8510, green: 0.1765, blue: 0.1765, alpha: 1)
        static let inkBlack = NSColor(srgbRed: 0.1137, green: 0.1137, blue: 0.1216, alpha: 1)
        static let inkBlue = NSColor(srgbRed: 0.1216, green: 0.3098, blue: 0.8196, alpha: 1)
        static let page = NSColor(srgbRed: 1.0000, green: 1.0000, blue: 1.0000, alpha: 1)
        /// 注釈ツールの色選択に並べる順番
        static let highlightPalette: [NSColor] = [yellow, green, blue, pink, orange]
        static let penPalette: [NSColor] = [inkBlack, red, inkBlue]
    }

    enum Font {
        static let xs = SwiftUI.Font.system(size: 11, weight: .regular)
        static let sm = SwiftUI.Font.system(size: 12, weight: .regular)
        static let base = SwiftUI.Font.system(size: 13, weight: .regular)
        static let baseStrong = SwiftUI.Font.system(size: 13, weight: .semibold)
        static let md = SwiftUI.Font.system(size: 15, weight: .semibold)
        static let lg = SwiftUI.Font.system(size: 17, weight: .semibold)
        static let xl = SwiftUI.Font.system(size: 22, weight: .bold)
        /// 入力で署名を作るときに選べるフォント（アプリに同梱。SIL OFL）
        static let signatureFamilies: [String] = ["Klee One", "Zen Kurenaido", "Caveat", "Dancing Script"]
    }

    enum Space {
        static let s0: CGFloat = 0
        static let s1: CGFloat = 2
        static let s2: CGFloat = 4
        static let s3: CGFloat = 6
        static let s4: CGFloat = 8
        static let s5: CGFloat = 12
        static let s6: CGFloat = 16
        static let s7: CGFloat = 20
        static let s8: CGFloat = 24
        static let s9: CGFloat = 32
    }

    enum Radius {
        static let sm: CGFloat = 4
        static let md: CGFloat = 6
        static let lg: CGFloat = 10
        static let pill: CGFloat = 999
    }

    struct Shadow { let y: CGFloat; let blur: CGFloat; let opacity: Double }
    enum Shadows {
        static let page = Shadow(y: 1, blur: 3, opacity: 0.2)
        static let card = Shadow(y: 1, blur: 2, opacity: 0.1)
        static let pop = Shadow(y: 8, blur: 24, opacity: 0.18)
    }

    enum Motion {
        static let fast: Double = 0.12
        static let base: Double = 0.2
    }

    enum Layout {
        static let windowMinWidth: CGFloat = 900
        static let windowMinHeight: CGFloat = 600
        static let toolbarHeight: CGFloat = 52
        static let toolsPaneWidth: CGFloat = 260
        static let sidePaneWidth: CGFloat = 300
        static let sidePaneMin: CGFloat = 220
        static let sidePaneMax: CGFloat = 480
        static let thumbnailWidth: CGFloat = 120
        static let homeSidebarWidth: CGFloat = 200
        static let pageGap: CGFloat = 12
        static let hitTargetMin: CGFloat = 28
        static let signatureDefaultWidth: CGFloat = 160
    }
}

extension View {
    func tokenShadow(_ s: Tokens.Shadow) -> some View {
        shadow(color: .black.opacity(s.opacity), radius: s.blur / 2, x: 0, y: s.y)
    }
}
