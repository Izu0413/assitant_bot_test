# Architecture: PDF Desk（仮名。Adobe Acrobat の閲覧・注釈・Fill & Sign を作り直す社内ツール）

前提:
- `replica/recon.md` と `replica/features.csv` をもとにした設計。画面は S01〜S16、操作フローは F01〜F09 の番号で参照する。
- 動作環境は Mac 専用（macOS 14 以降）。
- 社内の各自の Mac で動かす。サーバー、アカウント、課金はない。
- 正式な名前は `/replica-brand` で決める。それまでは「PDF Desk」を仮の名前として使う。

## Stack

| layer | choice | why |
| --- | --- | --- |
| app | SwiftUI + AppKit（macOS 14 以降）, Swift 5.10 | すでに Swift を使っている。PDFKit の画面は AppKit 部品なので `NSViewRepresentable` でつなぐ |
| PDF | PDFKit（`PDFView` / `PDFDocument` / `PDFAnnotation`） | Apple 標準。表示、文字の選択、検索、注釈、フォーム入力、パスワード解除、ファイルへの書き戻しまで揃っている |
| 文書モデル | `NSDocument`（AppKit の文書型アプリの仕組み）を `ReferenceFileDocument` でつなぐ | タブ、保存、「別名で保存」、自動保存、バージョン履歴、取り消し・やり直し、外部での変更の検知を OS がやってくれる |
| database | SQLite + GRDB.swift | ホーム画面とコメント一覧を速く出すための写しだけを持つ。SwiftData は大量の写しを作り直す処理と相性がよくない |
| 秘密情報 | キーチェーン（Keychain） | 保存した署名の画像は暗号化して置く |
| auth | なし | Mac のログインユーザーをそのまま使う。作成者名の初期値は `NSFullUserName()` |
| payments / email | なし | 社内ツールのため |
| jobs | なし（アプリ内の非同期処理だけ） | 注釈の写しの作り直しとサムネイル作成は `Task` で裏で動かす |
| 配布 | Developer ID 署名と公証（notarization）をした .dmg、または会社の MDM で配る | App Store を通さずに社内へ配れる |
| プロジェクト | XcodeGen（既存の `project.yml` と同じ方式）。新しいディレクトリ `PDFDesk/` を作り、iOS アプリと分ける | 既存の WakePuri に影響を与えない |

構成の方針: マイクロサービスや同期サーバーは作らない。真実は PDF ファイルだけ（「ファイルが正本」）。共有は、今まで通り会社のファイルサーバーやメールで PDF を受け渡す。

## Schema

テーブルは 6つ。アクセス制御はデータベースではなく macOS のサンドボックスとファイル権限で行う（利用者は1人のため）。

全文は `replica/schema.sql` にある。要点:

| table | 役割 | 正本 |
| --- | --- | --- |
| documents | 最近使用・スター付き・前回のページ・サムネイル・ファイルを開き直すための参照情報（ブックマーク） | アプリ |
| annotation_index | コメント一覧の絞り込み・並べ替え用の写し | **PDF**（開いたとき・保存したときに作り直す） |
| annotation_read_state | 既読・未読（個人の情報なので PDF には書かない） | アプリ |
| signatures | 保存した署名・イニシャルの情報。画像そのものはキーチェーン | アプリ |
| stamps | 自社用スタンプのひな形（任意の機能） | アプリ |
| preferences | 作成者名、テーマ、ショートカット、初期の色 | アプリ |

PDF 側に書くもの（他の PDF ビューアでも見えるよう、PDF の仕様どおりに書く）:

| 項目 | PDF のキー | PDFKit での書き方 |
| --- | --- | --- |
| 注釈本体 | `/Subtype`, `/Rect`, `/QuadPoints`, `/InkList`, `/C`, `/CA`, `/Contents`, `/T`（作成者）, `/M`, `/CreationDate` | `PDFAnnotation` の標準プロパティ |
| 注釈の ID | `/NM` | `setValue(_:forAnnotationKey: .name)` |
| 返信 | 返信を別の Text 注釈として作り、`/IRT` で親を指す | `setValue(parent, forAnnotationKey: .inReplyTo)`（**要検証**） |
| ステータス・解決 | 返信注釈に `/State` と `/StateModel`（Review = Accepted / Rejected / Cancelled / Completed / None、Marked = 解決とチェックマーク） | 独自キーとして設定する（**要検証**） |
| フォーム入力値 | ウィジェット注釈の `/V` | `widgetStringValue` / `buttonWidgetState` |
| 署名・記号 | Stamp 注釈で、見た目のデータ（appearance stream）を持たせる。保存時に「平坦化して書き込む」も選べるようにする | 「難しいところ」の項を参照 |

## API

サーバーはないため、ここでいう API はアプリ内のサービスの呼び出し口を指す。すべて `@MainActor` の `DocumentController` と、裏で動く `IndexService` の中にある。

### F01 開いて移動する

| method | does | who | input | output | flow |
| --- | --- | --- | --- | --- | --- |
| `open(url:)` | 開くダイアログ・ドラッグ＆ドロップ・Finder から開く。暗号化されていれば S14 を出す | 利用者 | URL | `PDFDocument` のタブ | F01 |
| `unlock(password:)` | パスワード付き PDF を解除し、権限（コメントできるか等）を読み取る | 利用者 | String | Bool | F01 |
| `recentDocuments(filter:)` | ホーム画面の一覧を出す | 利用者 | all / starred | [Document] | F01 |
| `toggleStar(id:)` | スターを付ける・外す | 利用者 | UUID | — | F01 |
| `go(to:)` / `setDisplayMode` / `setZoom` | ページ移動、表示方法、ズーム | 利用者 | page / mode / scale | — | F01 |
| `restoreViewState(id:)` | 前回見ていたページとズームを戻す | 自動 | UUID | — | F01 |

### F02 検索する

| method | does | who | input | output | flow |
| --- | --- | --- | --- | --- | --- |
| `find(_:options:)` | 文書内を検索し、ヒットを順に出す（`beginFindString` を使う） | 利用者 | String, 大文字小文字・単語単位 | 結果を順次通知 | F02 |
| `findNext()` / `findPrevious()` | 次・前のヒットへ移る | 利用者 | — | 現在の選択 | F02 |
| `searchFolder(_:in:)` | フォルダ内の PDF を横断検索する（任意の機能） | 利用者 | String, フォルダ | [Hit] | F02 |

### F03〜F05 注釈

| method | does | who | input | output | flow |
| --- | --- | --- | --- | --- | --- |
| `addMarkup(type:selection:)` | 選んだ文字にハイライト・下線・取り消し線を付ける | 利用者 | 種類, `PDFSelection` | 注釈 | F03 |
| `addNote(at:text:)` / `addFreeText` | 付箋・テキストボックスを置く | 利用者 | ページ, 位置, 文字 | 注釈 | F03 |
| `addInk(paths:)` / `addShape(type:rect:)` | 手書き・図形を置く | 利用者 | 線のデータ / 範囲 | 注釈 | F05 |
| `updateAppearance(id:color:opacity:width:)` | 色・不透明度・線の太さを変える（Ctrl+E に相当） | 作成者 | 見た目の値 | — | F05 |
| `reply(to:text:)` | 返信を付ける（`/IRT` で親を指す） | 利用者 | 親の ID, 文字 | 返信注釈 | F04 |
| `setStatus(id:status:)` / `resolve(id:)` / `toggleCheck(id:)` | ステータスの設定・解決・チェック | 利用者 | ID, 値 | — | F04 |
| `delete(id:)` / `edit(id:text:)` | 削除・本文の編集 | 作成者 | ID | — | F03 |
| `comments(filter:sort:)` | コメント一覧（annotation_index から引く） | 利用者 | 種類・作成者・色・ステータス・日時・既読 | [Comment] と件数 | F04 |
| `markRead(id:)` | 既読にする | 自動・利用者 | ID | — | F04 |

### F06〜F08 Fill & Sign

| method | does | who | input | output | flow |
| --- | --- | --- | --- | --- | --- |
| `detectFields()` | 入力欄を一覧にする（ウィジェット注釈） | 自動 | — | [Field] | F06 |
| `setFieldValue(name:value:)` | 入力欄に値を入れる | 利用者 | 名前, 値 | — | F06 |
| `addFillText(at:text:fontSize:)` | 入力欄のない場所に文字を置く | 利用者 | 位置, 文字 | 注釈 | F06 |
| `addSymbol(kind:at:)` | ✓ ×・点・丸・線を置く | 利用者 | 種類, 位置 | 注釈 | F08 |
| `addDate(at:format:)` | 今日の日付を文字として置く | 利用者 | 位置, 書式 | 注釈 | F08 |
| `createSignature(kind:source:data:)` | 署名を作り、キーチェーンに保存する | 利用者 | 種類, 方式, データ | Signature | F07 |
| `placeSignature(id:at:size:)` | 署名を置く（移動・拡大縮小できる） | 利用者 | ID, 位置, 大きさ | 注釈 | F07 |
| `deleteSignature(id:)` | 保存した署名を消す | 利用者 | ID | — | F07 |

### F09 保存・印刷

| method | does | who | input | output | flow |
| --- | --- | --- | --- | --- | --- |
| `save()` / `saveAs(url:flatten:)` | PDF に書き戻す。「平坦化して保存」を選ぶと、署名と入力内容をページの中身に焼き込み、あとから編集できなくする | 利用者 | URL, 平坦化するか | — | F09 |
| `print(options:)` | 印刷する。文書だけ / 注釈も含める / 入力欄だけを選べる | 利用者 | 選択 | — | F09 |
| `share()` | macOS の共有メニュー（メール、AirDrop、Teams 等）を出す | 利用者 | — | — | F09 |

Webhooks in / out: なし。Jobs: なし。アプリ内の裏処理は次の2つ。
- `IndexService.rebuild(document:)`: 開いたとき・保存したとき・外部で変更されたときに注釈の写しを作り直す。
- `ThumbnailService.render(document:)`: 開いたときにサムネイルを作る。

外部のサービスや Adobe の非公開 API は一切使わない。

## The parts that bite

- **署名の見た目を保存する:** PDFKit で `PDFAnnotation` の `draw(with:in:)` を上書きして描いても、その見た目は保存した PDF には残らない。対策として、まず「Stamp 注釈＋画像の見た目データ」を書く方法を試作で確認する。だめなら、保存時に該当ページだけを描き直して焼き込む（平坦化）方式を標準にする。**試作の1週目で決着をつける。**
- **返信・ステータスの互換性:** `/IRT` と `/State` を PDFKit がどこまで保存・読み込みできるかは未検証。Acrobat で開いたときに、返信やステータスとして見えるかを必ず確かめる。だめなら、返信は付箋の本文の中に履歴として書く簡易方式にする。
- **座標:** PDF のページ座標は左下が原点で、ページの回転（/Rotate）や切り抜き範囲（CropBox）もある。画面の座標からの変換は `PDFView.convert(_:to:)` だけを使い、自前で計算しない。
- **ファイルの競合:** 共有フォルダの PDF を他の人が同時に変更することがある。`NSDocument` の外部変更の検知（NSFilePresenter）を使い、「再読み込み／別名で保存」を選ばせる。
- **大きなファイル:** 数百ページや数百MBの PDF。サムネイルと写しの作り直しは裏で行い、ページ単位で少しずつ処理する。メインスレッドで `PDFDocument` 全体を走査しない。
- **権限とパスワード:** `allowsCommenting` と `allowsFormFieldEntry` を見て、使えないツールはグレー表示にする。パスワードは保存しない（キーチェーンにも入れない）。
- **サンドボックス:** 最近使ったファイルを開き直すには、セキュリティスコープ付きのブックマークが必要。ファイルが移動・削除されていたら、ホーム画面に「見つかりません」と出す。
- **取り消し・やり直し:** 注釈の追加・移動・削除・見た目の変更をすべて `UndoManager` に登録する。PDFKit は自分では登録しない。
- **安全性:** PDF 内の JavaScript は PDFKit では実行されない。リンクを開く前には確認を出す（外部 URL・ファイル起動）。
- **時刻:** 注釈の日時は PDF の日付形式（`D:YYYYMMDDHHmmSSOHH'mm'`）で、時差の情報を付けて書く。画面には Mac の地域設定で表示する。
- **@メンション:** 人の一覧を持つサーバーがないため、v1 では「@名前」をただの文字として扱う。通知は送らない（features.csv では should 扱い。社内の人の一覧と連携するときに改めて検討する）。

## Build order

### 1. 最小の一通り（1〜2週間）：開く → ハイライト → 署名 → 保存 → Acrobat で開いて確認

- 画面: S01（最低限）、S02、S07（署名だけ）、S08（手書きだけ）
- テーブル: documents、signatures
- メソッド: `open`、`addMarkup(highlight)`、`createSignature(drawn)`、`placeSignature`、`save`
- 終わりの条件: 保存した PDF を Acrobat Reader とプレビュー.app で開いて、ハイライトと署名がどちらにも表示されること。上の「署名の見た目を保存する」の方式をここで決める。

### 2. 必須機能（must 24件、3〜4週間）

- 閲覧（S02・S04・S09・S14）: タブ、ズーム、ページ移動、サムネイル、しおり、検索、パスワード、権限
- 注釈（S05・S06）: 下線・取り消し線・付箋・テキストボックス・手書き、コメント一覧、返信、編集と削除。annotation_index も作る
- Fill & Sign（S07・S08）: 入力欄への入力、入力欄のない場所への文字、署名の3方式、保存して使い回し
- 保存と印刷（S13）: 仕様どおりの書き戻し、注釈を含めるかを選べる印刷
- ホーム（S01）: 最近使用

### 3. 推奨機能（should 15件）→ 任意機能（could 9件）

- 推奨: イニシャル、記号、日付、図形、見た目の設定、解決と既読、絞り込みと並べ替え（**ステータスでの絞り込みを確実に動かす**。本家の弱点）、作成者名、表示方法、ダークモード、閲覧モード、取り消し、ショートカット
- 任意: ステータスの細かい設定、多角形と雲形、自社スタンプ、フォルダ横断検索、添付ファイルとレイヤー、デジタル署名の状態表示、コメントの一覧印刷、スター付き

### 4. `/replica-entrepreneur` で見つかる改善

- まだ実行していない。Acrobat のレビューにある不満から、社内向けに直すべき点を加える。
