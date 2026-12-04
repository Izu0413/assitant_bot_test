# Build log: PDF Desk（仮）

| ID | date | status | missing | harder than expected |
| --- | --- | --- | --- | --- |
| 最小の一通り（S02・S07・S08・S14） | 2026-12-04 | partial（コードのみ、未ビルド） | 下の「未確認」をすべて。S01 は OS 標準の開くパネルで代用 | 署名の保存方法（下記） |

## 2026-12-04 最小の一通り：開く → ハイライト → 署名 → 保存

作ったもの（`PDFDesk/`）:
- `project.yml`（XcodeGen、macOS 14、サンドボックスでユーザーが選んだファイルだけ読み書き）
- `PDFDeskDocument`（ReferenceFileDocument。開く・保存・取り消し・やり直し）
- `PDFCanvasView` / `DeskPDFView`（PDFKit の表示。署名を置く・ドラッグで動かす）
- `AnnotationFactory`（ハイライト。/NM・/T・/M・/QuadPoints を入れる。複数行は1つの注釈にまとめる）
- `SignatureAnnotation` + `SignatureBurner`（画面では動かせる署名。保存時にページの中身へ焼き込む。ハイライトは注釈のまま残す）
- `SignatureSheet`（手書きで署名を作る。線の範囲で切り抜いた透明 PNG）
- `SignatureStore`（保存した署名の一覧）
- `PasswordSheet`（パスワード付き PDF を開く）
- `DocumentScreen`（ツールバーにハイライト ⇧⌘H と署名メニュー、ページ移動・ズーム、通知バー）
- テスト：`AnnotationFactoryTests`（3件）、`SignatureBurnerTests`（3件。焼き込み後も本文が文字のまま残るか、ハイライトが注釈のまま残るか、署名の位置に線が描かれているか、回転と切り抜き範囲が保たれるか）

決めたこと:
- **署名は保存時に焼き込む方式にした。** PDFKit は独自に描いた注釈の見た目を保存しないため（architecture.md の最大リスク）。ページを Quartz で描き直すので、本文の文字は文字のまま残る。保存した PDF では署名は動かせない（Acrobat の Fill & Sign も保存後は同様）。アプリを開いている間は動かせる。
- **パスワード付き PDF は開けるが、保存は止める。** そのまま保存すると暗号化が外れてしまうため。必須機能のマイルストーンで対応する。

未確認（Mac での作業が必要。この環境は Linux で Swift・Xcode がない）:
- [ ] `xcodegen generate` → Xcode でビルドが通るか
- [ ] ⌘U でテスト6件が通るか
- [ ] 保存した PDF を **Acrobat Reader** と **プレビュー.app** で開き、ハイライトと署名が表示されるか（試作の終わりの条件）
- [ ] Acrobat でハイライトにコメントを付けられるか（/QuadPoints の向きが正しいか）
- [ ] フォームの入力欄があるページに署名を置いて保存したとき、入力欄が壊れないか（注釈を新しいページへ移しているため。だめなら、入力欄のあるページは別の方法にする）
- [ ] 取り消し（⌘Z）で、ハイライト・署名の配置・移動が戻るか
- [ ] 署名を置くクリックが、回転したページやズーム中でも正しい位置になるか
- [ ] 画面キャプチャを `replica/clone-screens/S02.png` などに保存（replica-diff 用）

まだやっていないこと（次のマイルストーンへ）:
- 署名の拡大縮小・削除、入力と画像での署名作成、イニシャル
- 保存した署名をキーチェーンへ移す（いまはアプリのコンテナに PNG で保存）
- 下線・取り消し線・付箋・コメント一覧（S05）・サムネイル（S04）・検索（S09）・ホーム画面（S01）
