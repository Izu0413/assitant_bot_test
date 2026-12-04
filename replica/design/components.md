# Components: PDF Desk（仮）

- 元にしたもの: `replica/recon.md` の部品一覧と画面 S01〜S16。
- 方針: macOS 標準の部品（ツールバー、タブ、サイドバー、メニュー、シート、ボタン、テキスト欄）は**そのまま使い、見た目を変えない**。社内の利用者が慣れている操作に合わせるため。
- 独自に作るのは下の「独自部品」だけ。色や大きさは `Tokens.*` の名前で指定し、16進数の値を直接書かない。
- アイコン: SF Symbols を使う（Apple のプラットフォーム向けアプリなら利用できる）。Adobe のアイコン・ロゴ・スタンプ画像・ヘルプの文章は使わない。ラベルや空の状態の文言はすべて自分たちで書く。
- 文字: macOS 標準のシステムフォント（SF Pro / ヒラギノ角ゴシック）。署名用の手書き風フォントは OFL ライセンスのもの（tokens.json の `font.signature`）を同梱する。
- 共通のアクセシビリティ:
  - すべての操作をキーボードだけでできるようにする。
  - アイコンだけのボタンには `.help()`（ツールチップ）と `.accessibilityLabel` の両方を付ける。
  - 「視差効果を減らす」の設定がオンなら、アニメーションを止める。
  - 「コントラストを上げる」の設定がオンなら、枠線を濃くする。

## macOS 標準部品の使い方

| 部品 | 使う API | 使う画面 | メモ |
| --- | --- | --- | --- |
| ウィンドウとタブ | `DocumentGroup` + `NSWindow` のタブ機能 | S02 | 1ファイルにつき1タブ。未保存は閉じるボタンの●で示す（OS の標準） |
| ツールバー（S02 のグローバルバー） | `.toolbar` | S02 | 左：ツールの切替、右：検索・印刷・共有。ツールバーのカスタマイズを許可する |
| サイドバー | `NavigationSplitView` / `.inspector` | S01, S04, S05, S07 | 左＝ツール、右＝ナビゲーションとコメント。幅は `Layout.sidePane*` |
| メニュー | `CommandGroup` / `CommandMenu` | 全体 | すべての機能をメニューにも出す（ショートカットを覚えられる） |
| シート・ダイアログ | `.sheet` / `.alert` / `.fileImporter` | S08, S12, S14 | 署名作成とパスワード入力はシートで出す |
| 印刷 | `PDFDocument.printOperation` | S13 | OS 標準の印刷ダイアログに、注釈を含めるかの選択肢を足す |
| 検索欄 | `.searchable` または `NSSearchField` | S09 | ⌘F で選択された状態になる。Esc で閉じる |
| 設定 | `Settings` シーン | S11 | 一般・注釈・署名・表示の4タブ |

## 独自部品

```
ToolButton（ツールの切替ボタン）
  variants  icon, icon+label
  sizes     28pt（Layout.hitTargetMin）、ツールバー内は OS 標準の大きさ
  states    default, hover（surface を少し濃く）, selected（selection 背景 + accent アイコン）,
            disabled（権限がないとき。tooltip に理由を出す）, focus-visible（2pt accent の枠）
  tokens    bg selection, icon accent, radius md, font sm
  a11y      ボタンとして読み上げる。選択中は .isSelected の特性を付ける。単キーのショートカット（H=ハイライト等）は設定で有効にしたときだけ
  used on   S03, S06, S07
```

```
PanelHeader（サイドパネルの見出し）
  variants  title only, title+actions（フィルター・並べ替え・…）
  states    default, 件数バッジあり
  tokens    font md, text, text-muted（件数）, border（下線）
  a11y      見出しとして読み上げる
  used on   S04, S05, S07
```

```
ThumbnailCell（ページのサムネイル）
  sizes     幅 Layout.thumbnailWidth、縦はページ比率どおり
  states    default, current（accent の 2pt 枠）, selected, loading（灰色の枠とスピナー）
  tokens    page shadow, radius sm, font xs（ページ番号）
  a11y      「ページ 3 / 12」と読み上げる。矢印キーで移動し、Return で表示する
  used on   S04
```

```
OutlineRow（しおり・レイヤーの行）
  states    collapsed, expanded, selected, current
  a11y      OutlineGroup の標準の動作に従う
  used on   S04
```

```
CommentCard（コメント一覧の1件）
  layout    [種類アイコン] 作成者・日時 / 引用した本文（2行で省略）/ 本文 / 返信 N件 / ✓解決
  states    unread（左端に accent の点）, read, selected（selection 背景）, resolved（文字を text-muted にして ✓ を表示）,
            editing（本文が入力欄になる）, status badge（承認・却下・完了）
  tokens    bg bg, border border, radius md, font base / sm, shadow card
  a11y      「ハイライト、山田、12月4日、3ページ、未読」のようにまとめて読み上げる。Return で該当ページへ移動、⌘Return で返信
  used on   S05
```

```
ReplyComposer（返信の入力欄）
  states    empty（ボタンは無効）, typing, posting
  tokens    border-input（枠）, accent（送信ボタン）, radius md
  a11y      ⌘Return で投稿、Esc で取り消し。@名前は v1 ではただの文字（候補は出さない）
  used on   S05
```

```
FilterBar（コメントの絞り込み）
  variants  種類, 作成者, 色, ステータス, 既読, 日付
  states    なし, 適用中（チップを表示し、件数を「12 / 40 件」の形で出す）, 0件（空の状態を出す）
  a11y      件数が変わったら VoiceOver に知らせる
  used on   S05
  note      本家ではステータスでの絞り込みが不安定（recon [32]）なので、確実に動かすことを受け入れ条件にする
```

```
AppearanceBar（注釈の見た目の設定。⌘E）
  parts     色の見本（Annot.highlightPalette / penPalette）, 不透明度スライダー（10〜100%）, 線の太さ（1, 2, 4, 8pt）
  states    注釈が選ばれていないとき＝次に作る注釈の初期値を設定する, 選ばれているとき＝その注釈を変更する
  tokens    radius pill（色の見本）, accent（選択中の枠）
  a11y      色の見本は「黄」のように色名を読み上げる（色だけで区別しない）
  used on   S06
```

```
SignatureTile（保存した署名）
  states    default, hover（削除ボタンを表示）, pressed, placing（カーソルに署名が付いてくる）
  tokens    bg bg, border border, radius md
  a11y      「署名 1、手書き」と読み上げる。Delete キーで削除の確認を出す
  used on   S07
```

```
SignaturePad（署名作成シートの本体、S08）
  tabs      入力 / 手書き / 画像
  入力      名前の入力欄 + Tokens.Font.signatureFamilies のフォント選択。プレビューを表示
  手書き    白い描画欄（ページと同じ色）。基準線と「クリア」ボタン。トラックパッドとペンタブレットに対応。線の色は Annot.inkBlack / inkBlue
  画像      ドロップ欄 + ファイル選択。PNG / JPEG / HEIC / TIFF。背景を自動で透明にする（白に近い色を抜く）
  states    empty（「適用」ボタンは無効）, filled, error（画像の形式が違う・大きすぎる）, 「署名を保存」チェックあり／なし
  a11y      手書きタブは VoiceOver では「入力」タブを使うよう案内する
  used on   S08
```

```
PlacedObject（ページ上に置いた文字・記号・署名）
  states    selected（四隅のつまみと枠）, moving, resizing（縦横比を固定）, editing（文字のとき）
  tokens    accent（枠とつまみ）, radius sm
  a11y      矢印キーで1pt、Shift+矢印で10pt動かす。Delete で削除
  used on   S02（Fill & Sign 中）
```

```
InfoBar（文書の上部の通知バー、S15）
  variants  info（info-bar-bg：署名・フォームのお知らせ）, warning（warning-bar-bg + warning-text：権限の制限・外部で変更された）
  states    閉じるボタンあり（文書ごとに閉じた状態を覚える）, アクションボタンあり（「再読み込み」など）
  tokens    font sm, radius 0（横幅いっぱい）, space s4
  a11y      表示されたら VoiceOver に知らせる。ボタンには Tab キーで移動できる
  used on   S02, S14, S15
```

```
PageControls（ページ番号とズーム。ページの下に浮かせて表示）
  parts     前へ / 「3 / 12」入力欄 / 次へ / ズーム −・%・＋ / 幅に合わせる
  states    default, 3秒操作がないと半透明, ページ番号の入力が不正
  tokens    bg surface（95%）, radius pill, shadow pop
  a11y      ⌘↑↓ で先頭・末尾、⌘+/− でズーム、⌘0 で実際のサイズ
  used on   S02, S16
```

```
EmptyState（空の状態）
  使う場所  S01 最近使用がない（「PDF をここにドロップ、または ⌘O」）, S05 コメントなし,
            S05 絞り込み結果が0件（「条件を外す」ボタン）, S07 保存した署名がない, S09 見つからない
  tokens    text-muted, font base, SF Symbols のアイコン 32pt
  a11y      文章だけで状況がわかるように書く
```

```
HomeRow / HomeTile（ホームの1ファイル）
  variants  一覧（行）, サムネイル（タイル）
  states    default, hover, selected, starred（★）, missing（ファイルが見つからない：薄く表示し「場所を探す」ボタン）
  a11y      Return で開く、⌘D でスター
  used on   S01
```

```
PasswordSheet（パスワード入力、S14）
  states    empty, wrong（欄を揺らしてから danger の文言を出す）, unlocking
  a11y      SecureField を使う。パスワードは保存しない（キーチェーンにも入れない）
  used on   S14
```

## 部品の確認

`PDFDesk/Sources/Design/ComponentGallery.swift` に、独自部品を単独で並べたプレビュー画面を置いた。Xcode のプレビューで、ライトとダークの両方を確認する。
