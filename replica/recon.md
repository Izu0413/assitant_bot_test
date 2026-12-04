# Recon map: Adobe Acrobat（デスクトップ版 Windows / Mac、2025-2026年の新UI）

Scope: PDFの閲覧・ナビゲーション、注釈（コメント）、Fill & Sign（フォーム入力・自分で署名）
For: 自社・業務用ツール（社内で使う PDF ビューア／注釈／署名ツール）
Date: 2026-12-04

> **調査方法と信頼度**
> - adobe.com と helpx.adobe.com は、このセッションのネットワーク設定ではページを直接開けなかった。そのため事実はすべて Web 検索結果の要約から取っている。Adobe の文章をそのまま写したものはなく、すべて言い換え。信頼度は中程度。
> - 推測で補った部分には「(推測)」と書いた。
> - Adobe は旧UIと新UI、さらに一部ユーザーだけの A/B テスト版を並行して出しているため、ヘルプによってボタン名が異なる。
> - 使ったのは公開情報だけ。アプリ本体・コード・通信内容は解析していない。

## Sources

| # | source | URL | notes |
| --- | --- | --- | --- |
| 1 | help: 画面構成の基本 | https://helpx.adobe.com/acrobat/using/workspace-basics.html | 左：すべてのツール／クイックアクション、中央：文書、右：ナビゲーションパネル |
| 2 | help: 新しい Acrobat | https://helpx.adobe.com/acrobat/learn-new-acrobat.html | 上部のグローバルバー（左にツール、右に検索・保存・印刷・共有） |
| 3 | help: 新ホーム画面 | https://helpx.adobe.com/uk/document-cloud/help/new-home-experience.chromeless.html | 最近使用（初期表示）、スター付き、一覧／サムネイル表示の切替 |
| 4 | help: 注釈・描画ツール | https://helpx.adobe.com/acrobat/current/commenting-pdfs.html | 注釈ツールの一覧、Ctrl+E でプロパティバー、不透明度 |
| 5 | help: 注釈（新索引） | https://helpx.adobe.com/acrobat/using/commenting-pdfs.html | テキストを選ぶと出るツールバー、「コメントを追加」して投稿 |
| 6 | help: コメントのプロパティ | https://helpx.adobe.com/acrobat/desktop/share-and-review-documents/manage-comment-preferences/set-comment-properties.html | 色・不透明度・アイコン、「現在の設定を既定にする」 |
| 7 | help: コメントの作成者名 | https://helpx.adobe.com/acrobat/desktop/share-and-review-documents/manage-comment-preferences/comments-author-name.html | 作成者名は初期状態でログイン名、変更も可能 |
| 8 | help: コメントの管理 | https://helpx.adobe.com/acrobat/current/comments.html | 並べ替え、返信スレッド、ステータス、@メンション、解決、チェックマーク |
| 9 | help: コメントの表示・フィルター | https://helpx.adobe.com/acrobat/desktop/share-and-review-documents/manage-reviews/view-comments.html | コメントパネルのフィルター |
| 10 | help: 未読・解決 | https://helpx.adobe.com/acrobat/desktop/share-and-review-documents/manage-reviews/unread-resolve-comments.html | 既読／未読、解決 |
| 11 | release notes: 2024年7月 | https://helpx.adobe.com/ca/acrobat/using/whats-new/2024-july.html | コメントパネル刷新、「投稿日時」フィルターと件数表示 |
| 12 | help: Fill & Sign | https://helpx.adobe.com/acrobat/current/fill-and-sign.html | テキスト追加、×・✓・点・丸・線、署名（入力・手書き・画像） |
| 13 | help: Fill & Sign（Reader） | https://helpx.adobe.com/reader/using/fill-and-sign.html | 入力欄を自動で検出、新UIではツールが左パネルに出る |
| 14 | help: Fill & Sign 新UI | https://helpx.adobe.com/acrobat/using/fill-and-sign-pdf-new-experience.html | A/B テスト版（64bit・英語版・プラグインなしの環境だけ） |
| 15 | help: Fill & Sign（新ツリー） | https://helpx.adobe.com/gr_en/acrobat/desktop/work-with-pdf-forms/fill-sign-forms/fill-sign.html | E-Sign から「フォームに入力」、記号の配置 |
| 16 | help: フォームへの入力 | https://helpx.adobe.com/acrobat/current/filling-pdf-forms.html | 入力欄のないフォームでも好きな位置に文字を置ける |
| 17 | help: 署名（Reader） | https://helpx.adobe.com/reader/desktop/sign-pdfs.html | 入力・手書き・画像の3方式、署名の保存とクラウド同期、使える画像形式 |
| 18 | help: PDF内の検索 | https://helpx.adobe.com/acrobat/current/searching-pdfs.html | Ctrl/Cmd+F の検索バー、高度な検索（別ウィンドウ） |
| 19 | help: 表示の調整 | https://helpx.adobe.com/acrobat/current/adjusting-pdf-views.html | ページ表示方法、ズーム、全画面、閲覧モード |
| 20 | help: キーボードショートカット | https://helpx.adobe.com/acrobat/using/keyboard-shortcuts.html | 1キーのショートカット（Z でズーム範囲指定など） |
| 21 | help: 表示テーマ | https://helpx.adobe.com/acrobat/desktop/get-set-up/preferences-and-settings/change-display.html | システムに合わせる／ダークグレー |
| 22 | help: サムネイル・しおり | https://helpx.adobe.com/acrobat/current/page-thumbnails-bookmarks-pdfs.html | 右のサイドパネル |
| 23 | help: レビュー用に共有 | https://helpx.adobe.com/acrobat/web/share-review-and-export/share-documents/share-pdfs-for-review.html | リンク共有、招待、期限、コメント許可 |
| 24 | help: パスワード付きPDF | https://helpx.adobe.com/acrobat/current/opening-secured-pdfs.html | 開くためのパスワードと権限パスワード、制限中の機能はグレー表示 |
| 25 | help: 保護ビュー | https://helpx.adobe.com/lv/acrobat/desktop/protect-documents/use-protected-view/protect-view-mode.html | Windows で信頼されていないファイルに黄色いバー |
| 26 | help: 署名の検証 | https://helpx.adobe.com/acrobat/current/validating-digital-signatures.html | 文書上部の青いバー、署名パネル |
| 27 | help: 印刷（Reader） | https://helpx.adobe.com/uk/reader/desktop/print-pdfs.html | 注釈とフォームの印刷方法、注釈の一覧印刷 |
| 28 | help: Reader FAQ | https://helpx.adobe.com/il_en/reader/desktop/faq.html | 無料版で使える注釈と Fill & Sign |
| 29 | pricing: エディション比較 | https://www.adobe.com/acrobat/pricing/compare-versions-v2.html | Reader / Standard / Pro で使える機能の違い |
| 30 | review: TechRadar | https://www.techradar.com/pro/software-services/adobe-acrobat-reader-2024-review | 有料機能には青いアスタリスクを付けて購入を促す |
| 31 | release notes: デスクトップ | https://helpx.adobe.com/acrobat/desktop/whats-new/release-notes.html | 2025-2026 年の変更 |
| 32 | community: ステータスで絞り込めない | https://community.adobe.com/questions-9/can-no-longer-filter-by-comment-status-completed-rejected-etc-with-new-acrobat-ui-1297637 | 新UIではステータスでの絞り込みが不安定 |
| 33 | community: 返信の並び順 | https://community.adobe.com/questions-9/show-comment-replies-in-ascending-date-order-1265400 | 返信だけを並べ替えることはできない |
| 34 | store: Mac App Store | https://apps.apple.com/gb/app/id469337564 | Reader の掲載ページ |

## Core loop

受け取った PDF を開き、読みながらハイライトやコメントを付け、フォームに入力して自分で署名し、保存して送り返す。

## Screens

| ID | screen | route / how to reach | purpose | key components | states seen |
| --- | --- | --- | --- | --- | --- |
| S01 | ホーム | 起動時、またはホームタブ | 最近使ったファイルを開き直す | 左のナビ（最近使用／スター付き）、一覧とサムネイルの切替、ファイルの行ごとのメニュー、ファイルを開くボタン | 空（新規ユーザー）(推測)、一覧あり、サインインの有無 |
| S02 | 文書ビュー | PDFを開く（1ファイル1タブ） | 閲覧と作業の中心画面 | タブバー、グローバルバー、左のツールパネル、中央の文書、右のナビパネル、ページ移動とズームの操作部 (推測)、文書上部の通知バー | 読み込み中 (推測)、表示中、破損ファイルのエラー (推測) |
| S03 | すべてのツール | グローバルバー → すべてのツール | 機能の入口 | 分類されたツールの一覧 | Reader では有料機能に購入を促す印 |
| S04 | 右ナビパネル | 右側のアイコン | ページ移動 | ページサムネイル、しおり、添付ファイル、レイヤー、署名パネル | 空（しおりがない）、パネルの開閉 |
| S05 | コメントパネル | 右側 → コメント | 注釈の一覧と管理 | スレッド表示、返信欄、@メンション、解決の✓、オプション（並べ替え・ステータス・チェックマーク）、フィルターと件数 | 空、絞り込み中、コメント権限がない |
| S06 | 注釈ツールバー＋プロパティ | コメントツールを選ぶ、または Ctrl+E | 注釈を作る・見た目を変える | ツールボタン、色・線の太さ・不透明度、右クリックメニュー → プロパティ | ツール選択中、権限がなくグレー表示 |
| S07 | Fill & Sign パネル | グローバルバー → E-Sign（左パネルに表示） | 入力と自分での署名 | フォームに入力、テキスト追加、×・✓・点・丸・線、署名を追加、イニシャルを追加、署名の依頼（ここから先は対象外） | 入力欄のあるフォーム、入力欄のないフォーム、署名の保存あり／なし |
| S08 | 署名作成ダイアログ | 署名を追加／イニシャルを追加 | 署名を作る | 入力／手書き／画像のタブ、署名の保存チェック、適用ボタン | 未入力で適用できない (推測)、画像の形式エラー (推測) |
| S09 | 検索バー | Ctrl/Cmd+F | 文書内を検索 | 入力欄、前へ／次へ、件数 (推測) | 該当なし、ヒットあり |
| S10 | 高度な検索 | 検索バーの「…」→ 高度な検索（別ウィンドウ） | 複数ファイルの横断検索 | 検索範囲、検索オプション、結果一覧、書き出し | 検索結果あり |
| S11 | 環境設定 | メニュー → 環境設定 | 設定の変更 | カテゴリーの一覧（一般・注釈・ユーザー情報・ページ表示） | — |
| S12 | 共有ダイアログ | グローバルバー → 共有 | レビュー用に共有 | リンク設定、招待メール、メッセージ、期限、コメント許可の切替 | 誰でも閲覧可／招待した人だけ |
| S13 | 印刷ダイアログ | Ctrl/Cmd+P | 印刷 | プリンター、印刷範囲、サイズ調整、注釈とフォームの扱い、プレビュー | — |
| S14 | パスワード入力 | パスワード付きPDFを開く | 解除する | パスワード入力欄、エラー表示 (推測) | パスワード違い |
| S15 | 文書の通知バー | 文書の上部 | 状態を知らせる | 保護ビュー（黄色）、署名・証明済み（青）、フォームの案内 | 閉じられる（文書ごと） |
| S16 | 閲覧モード／全画面 | 表示メニュー | 読むことに集中する | ツールバーやパネルを隠す | — |

## Flows

```
F01 PDFを開いて移動する
    S01 → S02 → S04（サムネイルやしおりをクリック）
    happy path clicks: 3（ファイルを開く・パネルを開く・ページを選ぶ）
    edge: パスワード付き(S14)、破損ファイル、保護ビュー(S15)、とても大きいファイル

F02 文字を検索する
    S02 → S09（Ctrl+F・入力・Enter）→ 必要なら S10
    happy path clicks: 1 + 入力
    edge: 見つからない、画像だけのPDF（文字情報がない）、大文字小文字や単語単位の指定

F03 ハイライトしてコメントする
    S02 で文字を選ぶ → 表示されたツールバーの「コメントを追加」→ 入力して投稿 → S05 に表示される
    happy path clicks: 2 + 入力
    edge: Reader でコメント権限のないPDF、テキストのないPDF

F04 返信・解決・絞り込み
    S05: コメントを選ぶ → 返信（@メンション）→ 投稿 → ✓で解決 → フィルター
    happy path clicks: 返信 2、解決 1、絞り込み 2-3
    edge: ステータスでの絞り込みが不安定（[32]）、返信だけの並べ替えはできない（[33]）

F05 図形や手書きで書き込む
    S06: ツールを選ぶ（ペン・四角・円・矢印・雲形など）→ ドラッグ → Ctrl+E で色・太さを変える
    happy path clicks: 2
    edge: 消しゴム、今の設定を既定にする、図形の移動・変形

F06 フォームに入力する
    S02 → S07「フォームに入力」→ 自動で見つかった入力欄に打つ・チェックする
    happy path clicks: 2 + 入力
    edge: 入力欄がないフォーム（好きな位置に文字を置く）、ブラウザで開いたフォーム

F07 署名やイニシャルを入れる
    S07 → 署名を追加 → S08（入力／手書き／画像）→ 署名を保存 → 適用 → ページ上をクリック → 移動・拡大縮小
    happy path clicks: 初回 5、2回目以降 2（保存済みの署名を選ぶ・置く）
    edge: 署名後に文書を変えた場合（通知バーで警告）、画像の形式、保存した署名の削除

F08 チェックや日付などの記号を入れる
    S07 → ×・✓・点・丸・線を選ぶ → ページ上をクリック
    happy path clicks: 2
    edge: 日付専用のツールがあるかは未確認 (推測: テキストとして入れる)

F09 保存・共有・印刷する
    Ctrl+S ／ S12（リンク設定・招待・送信）／ S13（注釈を含めて印刷）
    happy path clicks: 保存 1、共有 3-4、印刷 2
    edge: 開いたままの付箋は通常印刷されない、共有された側はサインインが必要
```

## Components

| component | variants | states | used on |
| --- | --- | --- | --- |
| グローバルバー | — | ツール選択中 | S02 |
| タブ | 文書タブ、ホーム | 選択中、未保存（●）(推測) | S01, S02 |
| ツールボタン（アイコン） | 文字だけ、アイコン＋文字 | 通常、ホバー、選択中、無効、有料機能の印 | S03, S06, S07 |
| サイドパネル | 左（ツール用）、右（ナビ用） | 開いている、閉じている | S02, S04, S05, S07 |
| サムネイル一覧 | — | 現在のページ、選択中 | S04 |
| ツリー表示 | しおり、レイヤー | 開いている、閉じている | S04 |
| コメントカード | 注釈の種類ごと | 未読、既読、解決済み、選択中 | S05 |
| 返信入力欄 | @メンション候補つき | 空、入力中 | S05 |
| 選択時のツールバー | 文字選択用、画像選択用 | 表示、非表示 | S02 |
| プロパティバー | 色、太さ、不透明度、フォント | — | S06 |
| カラーピッカー | — | — | S06 |
| フィルター | 種類、作成者、色、ステータス、既読、投稿日時 | 件数を表示 | S05 |
| モーダルダイアログ | 署名作成、パスワード入力、共有、印刷、環境設定 | 開いている、エラー | S08, S12-S14, S11 |
| 署名を描く場所 | 入力、手書き、画像 | 空、描画中、確定 | S08 |
| 配置したオブジェクト | 文字、記号、署名 | 選択中（つまみが出る）、移動中 | S02 |
| 通知バー | 情報（青）、警告（黄色） | 閉じられる | S15 |
| ページ移動・ズーム操作 | — | — | S02 |
| トースト | 保存完了など (推測) | — | 全体 |

## Inferred data model

```
User          id, display_name, comment_author_name, theme (system | dark), preferences(json)
              evidence: [7] 作成者名, [21] テーマ
              confidence: high

Document      id, owner_id, file_path or storage_key, title, page_count, starred,
              last_opened_at, last_page, encrypted, permissions(json)
              evidence: S01 最近使用・スター付き, [24] パスワード・権限
              confidence: high（last_page は推測）

Annotation    id, document_id, page, type
                (highlight | underline | strikeout | caret | replace | note | freetext | callout
                 | ink | line | arrow | rect | oval | polygon | polyline | cloud | stamp),
              geometry(json: 位置と大きさ、文字範囲、手書きの線), color, opacity, stroke_width,
              icon, contents, quoted_text, author, created_at, updated_at,
              resolved, checked, read_state
              evidence: [4][5][6][8][10]
              confidence: high（項目名は PDF の注釈の仕様に合わせた推測）

Reply         id, annotation_id, author, body, mentions[], created_at
              evidence: [8] 返信スレッドと@メンション
              confidence: high

ReviewStatus  annotation_id, reviewer, status (none | accepted | rejected | cancelled | completed), set_at
              evidence: [8]
              confidence: medium

FillObject    id, document_id, page, kind (text | cross | check | dot | circle | line | signature | initials),
              geometry, text, font_size, signature_id
              evidence: [12][15]
              confidence: medium（Fill & Sign の配置物をコメントと別に持つかは推測）

FormFieldValue  document_id, field_name, value
              evidence: [13] 入力欄の自動検出
              confidence: high

Signature     id, user_id, kind (signature | initials), source (typed | drawn | image),
              data (画像・描画データ・入力した文字), font, created_at
              evidence: [17]
              confidence: high

Share         id, document_id, access (anyone_with_link | invited_only), invitees[],
              message, deadline, can_comment, created_at
              evidence: [23]
              confidence: medium（業務用ツールでは対象外にしてもよい）
```

Relationships: User 1-n Document, Document 1-n Annotation, Annotation 1-n Reply, Annotation 1-n ReviewStatus, Document 1-n FillObject, User 1-n Signature, Signature 1-n FillObject, Document 1-n FormFieldValue, Document 1-n Share

設計メモ：注釈・入力値・署名は、最終的に PDF ファイル自体へ書き戻せるようにする。そうすれば他の PDF ビューアで開いても表示される。データベースに持つのは、一覧表示や検索のための写しという位置づけ。

## Feature matrix

`features.csv` を参照。must: 24、should: 15、could: 9、skip: 7。

## Out of scope (cannot or should not be cloned)

- Adobe のクラウド連携（Document Cloud、別端末との同期、スター付きのクラウド保存）。社内の保存先で代わりにする。
- Acrobat Sign の署名依頼の流れ、法的効力のある電子署名やタイムスタンプ。認証局との契約や法規制への対応が必要になる。
- AI アシスタントと生成要約。Adobe 独自のサービス。
- PDF の編集・変換・OCR。今回の範囲外。
- Adobe のロゴ、アイコン、「Acrobat」などの名前、ヘルプの文章、標準スタンプの画像。
- 有料機能に購入を促す仕組み。社内ツールには不要。
- 保護ビューや JavaScript を実行させないための仕組み（Adobe 独自のセキュリティ機能）。こちらは表示エンジン側の安全な設定で代わりにする。

## Size

画面 16、操作フロー 9、データの種類（エンティティ） 9。

難しいところ：
1. PDF の表示品質と速度。大きなファイルや、文字の位置を正確に取ること。
2. 注釈・フォーム入力・署名を、PDF の仕様どおりにファイルへ書き戻すこと。他の PDF ビューアとの互換性も含む。
3. 手書きの署名や図形の扱い（ページの回転・ズームを考慮した座標変換）と、デスクトップアプリ化（ファイルの関連付け、オフラインでの動作）。

Size: **M〜L**
- 既存のオープンソースの PDF 表示エンジン（例：PDF.js）と書き込みライブラリを使い、Web アプリ（またはデスクトップ用にラップしたもの）として作るなら、閲覧・注釈・Fill & Sign の主要機能で M（数週間）。
- コメントのやり取り（共有・メンション・ステータス）や細部までの再現まで含めると L（1四半期）。
