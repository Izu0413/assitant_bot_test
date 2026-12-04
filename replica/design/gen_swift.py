#!/usr/bin/env python3
"""tokens.json から PDFDesk/Sources/Design/DesignTokens.swift を作る。標準ライブラリだけ。

    python3 replica/design/gen_swift.py

Web 版の tokens.css / Tailwind の設定の代わり。部品はこのファイルの
Tokens.Color.text のような名前だけを使い、色の値（16進数）を直接書かない。
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "replica", "design", "tokens.json")
OUT = os.path.join(ROOT, "PDFDesk", "Sources", "Design", "DesignTokens.swift")


def camel(name):
    parts = name.replace("_", "-").split("-")
    return parts[0] + "".join(p[:1].upper() + p[1:] for p in parts[1:])


def rgb(hexstr):
    h = hexstr.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


def ns(hexstr):
    r, g, b = rgb(hexstr)
    return "NSColor(srgbRed: %.4f, green: %.4f, blue: %.4f, alpha: 1)" % (r, g, b)


def main():
    t = json.load(open(SRC, encoding="utf-8"))
    light, dark = t["color"]["light"], t["color"]["dark"]
    if set(light) != set(dark):
        sys.exit("light と dark の役割名が一致していません: %s" % sorted(set(light) ^ set(dark)))
    annot = {k: v for k, v in t["color"]["annot"].items() if not k.startswith("_")}

    L = []
    w = L.append
    w("// このファイルは replica/design/gen_swift.py が tokens.json から作る。直接編集しない。")
    w("import AppKit")
    w("import SwiftUI")
    w("")
    w("enum Tokens {")
    w("    /// AppKit 用の画面の色（PDFView の背景など）。ライト・ダークで自動的に切り替わる。")
    w("    enum AppKitColor {")
    for k in light:
        w("        static let %s = dynamic(\"%s\", light: %s, dark: %s)" % (camel(k), k, ns(light[k]), ns(dark[k])))
    w("")
    w("        private static func dynamic(_ name: String, light: NSColor, dark: NSColor) -> NSColor {")
    w("            NSColor(name: NSColor.Name(\"pdfdesk.\" + name)) { appearance in")
    w("                let match = appearance.bestMatch(from: [.aqua, .darkAqua, .vibrantLight, .vibrantDark])")
    w("                return (match == .darkAqua || match == .vibrantDark) ? dark : light")
    w("            }")
    w("        }")
    w("    }")
    w("")
    w("    /// SwiftUI 用の画面の色。")
    w("    enum Color {")
    for k in light:
        w("        static let %s = SwiftUI.Color(nsColor: AppKitColor.%s)" % (camel(k), camel(k)))
    w("    }")
    w("")
    w("    /// PDF に書き込む注釈の色。ページは常に白なのでテーマで変えない。")
    w("    enum Annot {")
    for k, v in annot.items():
        w("        static let %s = %s" % (camel(k), ns(v)))
    w("        /// 注釈ツールの色選択に並べる順番")
    w("        static let highlightPalette: [NSColor] = [yellow, green, blue, pink, orange]")
    w("        static let penPalette: [NSColor] = [inkBlack, red, inkBlue]")
    w("    }")
    w("")
    w("    enum Font {")
    for k, v in t["type"].items():
        weight = {400: ".regular", 500: ".medium", 600: ".semibold", 700: ".bold"}[v["weight"]]
        w("        static let %s = SwiftUI.Font.system(size: %d, weight: %s)" % (camel(k), v["size"], weight))
    w("        /// 入力で署名を作るときに選べるフォント（アプリに同梱。SIL OFL）")
    w("        static let signatureFamilies: [String] = %s" % json.dumps(t["font"]["signature"], ensure_ascii=False))
    w("    }")
    w("")
    w("    enum Space {")
    for i, v in enumerate(t["space"]):
        w("        static let s%d: CGFloat = %d" % (i, v))
    w("    }")
    w("")
    w("    enum Radius {")
    for k, v in t["radius"].items():
        w("        static let %s: CGFloat = %d" % (camel(k), v))
    w("    }")
    w("")
    w("    struct Shadow { let y: CGFloat; let blur: CGFloat; let opacity: Double }")
    w("    enum Shadows {")
    for k, v in t["shadow"].items():
        w("        static let %s = Shadow(y: %s, blur: %s, opacity: %s)" % (camel(k), v["y"], v["blur"], v["opacity"]))
    w("    }")
    w("")
    w("    enum Motion {")
    for k, v in t["motion"].items():
        w("        static let %s: Double = %s" % (camel(k), v))
    w("    }")
    w("")
    w("    enum Layout {")
    for k, v in t["layout"].items():
        w("        static let %s: CGFloat = %d" % (camel(k), v))
    w("    }")
    w("}")
    w("")
    w("extension View {")
    w("    func tokenShadow(_ s: Tokens.Shadow) -> some View {")
    w("        shadow(color: .black.opacity(s.opacity), radius: s.blur / 2, x: 0, y: s.y)")
    w("    }")
    w("}")

    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write("\n".join(L) + "\n")
    print("wrote", os.path.relpath(OUT, ROOT))


if __name__ == "__main__":
    main()
