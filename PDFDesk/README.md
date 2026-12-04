# PDF Desk（仮）

社内用の PDF ビューア。閲覧・ハイライト・自分で署名して保存する、の試作。
設計は `../replica/architecture.md`、進み具合は `../replica/build-log.md`。

## 動かし方（Mac）

```bash
brew install xcodegen         # 初回だけ
cd PDFDesk
xcodegen generate
open PDFDesk.xcodeproj
```

Xcode で ⌘R で起動、⌘U でテスト。macOS 14 以降。

デザイントークンを変えたら、リポジトリのルートで:

```bash
python3 .claude/skills/replica-design/contrast.py replica/design/tokens.json
python3 replica/design/gen_swift.py
```

## 試作の確認手順

1. 起動して、署名やハイライトを付けたい PDF を開く
2. 文字をドラッグで選び、ツールバーのハイライト（⇧⌘H）
3. ツールバーの署名 → 新しい署名を作成… → 書いて「作成して置く」→ ページ上をクリック
4. 署名をドラッグで動かす。⌘Z で戻ることも確認
5. ⌘S で保存し、同じファイルを Acrobat Reader とプレビュー.app で開いて、両方に表示されるか見る
